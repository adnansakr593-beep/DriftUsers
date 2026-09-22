const functions = require('firebase-functions/v1');
const admin = require('firebase-admin');
admin.initializeApp();

const db = admin.firestore();
const messaging = admin.messaging();

const EARTH_RADIUS_KM = 6371;
const DRIVER_SEARCH_RADIUS_KM = 15;

function haversineKm(lat1, lon1, lat2, lon2) {
  const toRad = (v) => (v * Math.PI) / 180;
  const dLat = toRad(lat2 - lat1);
  const dLon = toRad(lon2 - lon1);
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(toRad(lat1)) *
      Math.cos(toRad(lat2)) *
      Math.sin(dLon / 2) *
      Math.sin(dLon / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return EARTH_RADIUS_KM * c;
}

async function getRiderToken(userId) {
  const doc = await db.collection('fcm_tokens').doc(userId).get();
  return doc.exists ? doc.data().token : null;
}

async function getDriverToken(driverId) {
  const doc = await db.collection('driver_fcm_tokens').doc(driverId).get();
  return doc.exists ? doc.data().token : null;
}

async function sendToToken(token, notification, data) {
  if (!token) return;
  try {
    await messaging.send({
      token,
      notification,
      data: Object.fromEntries(
        Object.entries(data || {}).map(([k, v]) => [k, String(v)])
      ),
      android: { priority: 'high' },
      apns: { payload: { aps: { sound: 'default' } } },
    });
  } catch (err) {
    console.error('sendToToken failed', token, err.message);
  }
}

// ─────────────────────────────────────────────────────────────────────────
// New ride_requests document -> notify every nearby online & available
// driver who has not already declined it.
// ─────────────────────────────────────────────────────────────────────────
exports.onRideRequestCreated = functions.firestore
  .document('ride_requests/{requestId}')
  .onCreate(async (snap, context) => {
    const request = snap.data();
    const userGeo = request.userLocation;
    if (!userGeo) return null;

    const driversSnap = await db
      .collection('drivers')
      .where('isOnline', '==', true)
      .where('isAvailable', '==', true)
      .get();

    const rejectedBy = request.rejectedBy || [];
    const sends = [];

    driversSnap.forEach((driverDoc) => {
      if (rejectedBy.includes(driverDoc.id)) return;
      const driver = driverDoc.data();
      const loc = driver.currentLocation;
      if (!loc) return;

      const distanceKm = haversineKm(
        userGeo.latitude,
        userGeo.longitude,
        loc.latitude,
        loc.longitude
      );
      if (distanceKm > DRIVER_SEARCH_RADIUS_KM) return;

      sends.push(
        getDriverToken(driverDoc.id).then((token) =>
          sendToToken(
            token,
            {
              title: 'New ride request nearby',
              body: `${request.userName || 'A rider'} offered EGP ${
                request.offeredPrice || 0
              } • ${distanceKm.toFixed(1)} km away`,
            },
            { type: 'ride_request_new', requestId: context.params.requestId }
          )
        )
      );
    });

    await Promise.all(sends);
    return null;
  });

// ─────────────────────────────────────────────────────────────────────────
// ride_requests status transitions -> notify the rider immediately when a
// driver accepts, and notify the rider if the request is cancelled.
// ─────────────────────────────────────────────────────────────────────────
exports.onRideRequestUpdated = functions.firestore
  .document('ride_requests/{requestId}')
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();
    if (before.status === after.status) return null;

    const riderToken = await getRiderToken(after.userId);

    if (after.status === 'accepted') {
      await sendToToken(
        riderToken,
        {
          title: 'Driver found!',
          body: 'A driver accepted your ride request and is on the way.',
        },
        { type: 'ride_request_accepted', requestId: context.params.requestId }
      );
    } else if (after.status === 'cancelled' && before.status === 'pending') {
      await sendToToken(
        riderToken,
        {
          title: 'Ride request cancelled',
          body: 'Your ride request was cancelled.',
        },
        { type: 'ride_request_cancelled', requestId: context.params.requestId }
      );
    }
    return null;
  });

// ─────────────────────────────────────────────────────────────────────────
// trips document status transitions -> notify both rider and driver for
// every stage of the trip lifecycle.
// ─────────────────────────────────────────────────────────────────────────
const TRIP_NOTIFICATIONS = {
  driverEnRoute: {
    rider: { title: 'Driver on the way', body: 'Your driver is heading to your pickup point.' },
  },
  arrived: {
    rider: { title: 'Driver has arrived', body: 'Your driver is waiting at the pickup point.' },
  },
  inProgress: {
    rider: { title: 'Trip started', body: 'Your trip is now in progress.' },
    driver: { title: 'Trip started', body: 'Trip marked as in progress.' },
  },
  completed: {
    rider: { title: 'Trip completed', body: 'You have arrived at your destination.' },
    driver: { title: 'Trip completed', body: 'Trip completed and earnings added.' },
  },
  cancelled: {
    rider: { title: 'Trip cancelled', body: 'Your trip was cancelled.' },
    driver: { title: 'Trip cancelled', body: 'The trip was cancelled.' },
  },
};

exports.onTripUpdated = functions.firestore
  .document('trips/{tripId}')
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();
    if (before.status === after.status) return null;

    const spec = TRIP_NOTIFICATIONS[after.status];
    if (!spec) return null;

    const tripId = context.params.tripId;
    const tasks = [];

    if (spec.rider) {
      tasks.push(
        getRiderToken(after.userId).then((token) =>
          sendToToken(token, spec.rider, {
            type: `trip_${after.status}`,
            tripId,
          })
        )
      );
    }
    if (spec.driver) {
      tasks.push(
        getDriverToken(after.driverId).then((token) =>
          sendToToken(token, spec.driver, {
            type: `trip_${after.status}`,
            tripId,
          })
        )
      );
    }

    await Promise.all(tasks);
    return null;
  });

// ─────────────────────────────────────────────────────────────────────────
// New trips document (created atomically alongside the accept transaction)
// -> immediate "driver en route" push, independent of the update trigger,
// so the very first status is never missed.
// ─────────────────────────────────────────────────────────────────────────
exports.onTripCreated = functions.firestore
  .document('trips/{tripId}')
  .onCreate(async (snap, context) => {
    const trip = snap.data();
    const riderToken = await getRiderToken(trip.userId);
    await sendToToken(
      riderToken,
      {
        title: 'Driver found!',
        body: `${trip.driverName || 'Your driver'} is on the way in a ${
          trip.vehicleModel || 'vehicle'
        }.`,
      },
      { type: 'trip_driverEnRoute', tripId: context.params.tripId }
    );
    return null;
  });

await db.runTransaction(async (transaction) => {
  const tripDoc = await transaction.get(tripRef);
  
  if (tripDoc.data().status !== 'pending') {
    throw new Error('Trip already accepted');
  }
  
  transaction.update(tripRef, {
    status: 'accepted',
    driverId: driverId,
  });
});