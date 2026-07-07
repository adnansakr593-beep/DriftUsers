# Created Files

## drift_app

### Core
| Path | Responsibility | Related Files |
|---|---|---|
| lib/core/config/app_config.dart | All constants (Firebase collections, API keys, prices, tile URLs) | Used everywhere |
| lib/core/di/injection.dart | Get_it registrations for all dependencies | main.dart |
| lib/core/error/exceptions.dart | Exception types (Server, Auth, Network, Upload, Location) | datasources |
| lib/core/error/failures.dart | Failure types for Either returns | repositories, cubits |
| lib/core/logging/app_logger.dart | Logger wrapper using package:logger | datasources, repos |
| lib/core/network/http_client.dart | HTTP client with get/post/getList methods | geocoding, routing, image upload |
| lib/core/network/retry_policy.dart | Exponential backoff retry utility | optional use |
| lib/core/theme/app_theme.dart | Dark and Light ThemeData | main.dart |
| lib/core/theme/theme_cubit.dart | ThemeCubit with SharedPreferences persistence | main.dart, map_drawer |
| lib/core/utils/extensions.dart | Extensions: ColorScheme, String, DateTime, Context | pages, widgets |
| lib/core/utils/safe_cubit.dart | SafeCubit base class preventing emit-after-close | all cubits |
| lib/core/utils/stream_manager.dart | StreamManager mixin for auto stream cancellation | SafeCubit |
| lib/core/utils/typedefs.dart | EitherFailure<T> and ResultStream<T> type aliases | repos, use cases |

### Auth Feature
| Path | Responsibility | Related Files |
|---|---|---|
| lib/features/auth/data/datasources/auth_remote_datasource.dart | Firebase Auth + Firestore user creation | auth_repository_impl |
| lib/features/auth/data/models/user_model.dart | Firestore DTO extending AppUser | auth_remote_datasource |
| lib/features/auth/data/repositories/auth_repository_impl.dart | Wraps datasource with Either<Failure> | AuthRepository |
| lib/features/auth/domain/entities/app_user.dart | Pure Dart user entity | user_model, auth cubits |
| lib/features/auth/domain/repositories/auth_repository.dart | Abstract AuthRepository contract | impl, use cases |
| lib/features/auth/domain/usecases/sign_in_usecase.dart | SignIn business logic | AuthCubit |
| lib/features/auth/domain/usecases/sign_up_usecase.dart | SignUp business logic | AuthCubit |
| lib/features/auth/domain/usecases/sign_in_google_usecase.dart | Google SignIn business logic | GoogleAuthCubit |
| lib/features/auth/domain/usecases/sign_out_usecase.dart | SignOut business logic | AuthCubit |
| lib/features/auth/domain/usecases/forgot_password_usecase.dart | Password reset email | ForgotPasswordCubit |
| lib/features/auth/presentation/cubit/auth_cubit.dart | Email sign in/up/out state | main.dart provider |
| lib/features/auth/presentation/cubit/auth_state.dart | AuthInitial/Loading/Success/Error | auth_cubit (part of) |
| lib/features/auth/presentation/cubit/google_auth_cubit.dart | Google sign in state | main.dart provider |
| lib/features/auth/presentation/cubit/google_auth_state.dart | GoogleAuthInitial/Loading/Success/Error | google_auth_cubit |
| lib/features/auth/presentation/cubit/forgot_password_cubit.dart | Password reset state | main.dart provider |
| lib/features/auth/presentation/cubit/forgot_password_state.dart | ForgotPasswordInitial/Loading/Sent/Error | forgot_password_cubit |
| lib/features/auth/presentation/pages/sign_in_page.dart | Email + Google sign in UI | routes, SignUpPage |
| lib/features/auth/presentation/pages/sign_up_page.dart | Create account UI | routes, SignInPage |
| lib/features/auth/presentation/pages/forgot_password_page.dart | Send reset email UI | routes |

### Map Feature
| Path | Responsibility | Related Files |
|---|---|---|
| lib/features/map/data/datasources/geocoding_datasource.dart | Nominatim API calls with LRU cache | geocoding_repository_impl |
| lib/features/map/data/datasources/routing_datasource.dart | OSRM API + straight-line fallback | routing_repository_impl |
| lib/features/map/data/repositories/geocoding_repository_impl.dart | Either wrapper for geocoding | GeocodingRepository |
| lib/features/map/data/repositories/routing_repository_impl.dart | Either wrapper for routing | RoutingRepository |
| lib/features/map/domain/entities/place_suggestion.dart | Geocoding result entity | suggestions_list, map_cubit |
| lib/features/map/domain/entities/route_result.dart | Route entity + PolylineDecoder | map_cubit, map_page |
| lib/features/map/domain/repositories/geocoding_repository.dart | Abstract geocoding contract | impl, use case |
| lib/features/map/domain/repositories/routing_repository.dart | Abstract routing contract | impl, use case |
| lib/features/map/domain/usecases/search_places_usecase.dart | Search autocomplete | MapCubit |
| lib/features/map/domain/usecases/get_route_usecase.dart | OSRM route fetch | MapCubit |
| lib/features/map/domain/usecases/reverse_geocode_usecase.dart | Lat/lng → address | add_location_page |
| lib/features/map/presentation/cubit/map_cubit.dart | GPS, search, route, tile state | map_page |
| lib/features/map/presentation/cubit/map_state.dart | MapState with all map fields | map_cubit (part of) |
| lib/features/map/presentation/pages/map_page.dart | Main rider screen with full map UI | routes |
| lib/features/map/presentation/widgets/build_handle.dart | Bottom sheet drag handle | trip_bottom_sheet |
| lib/features/map/presentation/widgets/fab_btn.dart | Circular FAB for map actions | map_page |
| lib/features/map/presentation/widgets/map_drawer.dart | End drawer with profile, settings | map_page |
| lib/features/map/presentation/widgets/map_drawer_about_dialog.dart | About dialog | map_drawer |
| lib/features/map/presentation/widgets/map_drawer_list_item.dart | Drawer row item | map_drawer |
| lib/features/map/presentation/widgets/map_drawer_logout.dart | Logout confirm + handler | map_drawer |
| lib/features/map/presentation/widgets/map_markers.dart | UserLocationMarker (pulsing), DestinationMarker | map_page |
| lib/features/map/presentation/widgets/mini_card.dart | Saved location chip with auto icon | map_page |
| lib/features/map/presentation/widgets/mode_info.dart | ModeInfo data class (icon, label, color) | trip_bottom_sheet, mode_tabs |
| lib/features/map/presentation/widgets/mode_tabs.dart | 4-mode tab row | trip_bottom_sheet |
| lib/features/map/presentation/widgets/price_editor.dart | Price +/- UI | trip_bottom_sheet |
| lib/features/map/presentation/widgets/route_info_widget.dart | Distance/duration display | trip_bottom_sheet |
| lib/features/map/presentation/widgets/search_bar_widget.dart | Search input with loading indicator | trip_bottom_sheet, add_location_page |
| lib/features/map/presentation/widgets/start_button.dart | StartButton + SearchingDriverWidget + DriverFoundWidget | trip_bottom_sheet |
| lib/features/map/presentation/widgets/suggestions_list.dart | Nominatim results list | trip_bottom_sheet |
| lib/features/map/presentation/widgets/trip_bottom_sheet.dart | Full bottom sheet for trip flow | map_page |

### Profile Feature
| Path | Responsibility | Related Files |
|---|---|---|
| lib/features/profile/data/datasources/profile_remote_datasource.dart | Firebase Auth + Firestore + ImgBB upload | profile_repository_impl |
| lib/features/profile/data/repositories/profile_repository_impl.dart | Either wrapper for profile ops | ProfileRepository |
| lib/features/profile/domain/repositories/profile_repository.dart | Abstract profile contract | impl, use cases |
| lib/features/profile/domain/usecases/update_display_name_usecase.dart | Name update business logic | ProfileCubit |
| lib/features/profile/domain/usecases/update_profile_picture_usecase.dart | Photo upload business logic | ProfileCubit |
| lib/features/profile/presentation/cubit/profile_cubit.dart | Name/photo update state | main.dart global provider |
| lib/features/profile/presentation/cubit/profile_state.dart | ProfileInitial/Updating/Success/Error | profile_cubit (part of) |
| lib/features/profile/presentation/pages/profile_page.dart | Profile page (navigation target) | routes |
| lib/features/profile/presentation/widgets/build_name_section.dart | Inline name editor | show_user_info |
| lib/features/profile/presentation/widgets/build_profile_pic.dart | Avatar with camera button | show_user_info |
| lib/features/profile/presentation/widgets/show_user_info.dart | Profile section for drawer | map_drawer |

### Saved Locations Feature
| Path | Responsibility | Related Files |
|---|---|---|
| lib/features/saved_locations/data/datasources/saved_locations_datasource.dart | Firestore CRUD for saved places | repository_impl |
| lib/features/saved_locations/data/models/saved_location_model.dart | Firestore DTO | datasource |
| lib/features/saved_locations/data/repositories/saved_locations_repository_impl.dart | Either wrapper | SavedLocationsRepository |
| lib/features/saved_locations/domain/entities/saved_location.dart | SavedLocation entity | everywhere in feature |
| lib/features/saved_locations/domain/repositories/saved_locations_repository.dart | Abstract contract | impl, use cases |
| lib/features/saved_locations/domain/usecases/add_location_usecase.dart | Add to Firestore | SavedLocationsCubit |
| lib/features/saved_locations/domain/usecases/delete_location_usecase.dart | Delete from Firestore | SavedLocationsCubit |
| lib/features/saved_locations/domain/usecases/update_location_usecase.dart | Update in Firestore | SavedLocationsCubit |
| lib/features/saved_locations/domain/usecases/watch_locations_usecase.dart | Real-time Firestore stream | SavedLocationsCubit |
| lib/features/saved_locations/presentation/cubit/saved_locations_cubit.dart | Manages Firestore stream + CRUD | map_page (local) |
| lib/features/saved_locations/presentation/cubit/saved_locations_state.dart | Initial/Loading/Loaded/Error | saved_locations_cubit |
| lib/features/saved_locations/presentation/pages/add_location_page.dart | Add/edit saved place sheet | map_page, options_dialog |
| lib/features/saved_locations/presentation/widgets/saved_location_options_dialog.dart | Long-press menu: Edit/Delete | map_page |

### Trips Feature
| Path | Responsibility | Related Files |
|---|---|---|
| lib/features/trips/data/datasources/trips_datasource.dart | Creates ride_requests in Firestore | trips_repository_impl |
| lib/features/trips/data/models/ride_request_model.dart | Ride request DTO | trips_datasource |
| lib/features/trips/data/models/trip_model.dart | Trip document DTO | (future use) |
| lib/features/trips/data/repositories/trips_repository_impl.dart | Either wrapper for trips | TripsRepository |
| lib/features/trips/domain/repositories/trips_repository.dart | Abstract trips contract | impl, use case |
| lib/features/trips/domain/usecases/start_trip_search_usecase.dart | Create Firestore ride request | TripCubit |
| lib/features/trips/presentation/cubit/trip_cubit.dart | Ride request creation state | (needs connecting to TripBottomSheet) |
| lib/features/trips/presentation/cubit/trip_state.dart | TripInitial/Loading/Searching/Error | trip_cubit (part of) |
| lib/features/trips/presentation/pages/history_page.dart | Past trips with filter UI | routes |

### Shared
| Path | Responsibility | Related Files |
|---|---|---|
| lib/shared/services/image_upload_service.dart | ImgBB CDN upload | profile_remote_datasource |
| lib/shared/services/location_service.dart | Geolocator wrapper | MapCubit |
| lib/shared/services/presence_service.dart | User online/offline Firestore updates | AuthWrapper, map_drawer_logout |
| lib/shared/widgets/app_button.dart | Reusable button with loading state | auth pages, dialogs |
| lib/shared/widgets/app_text_form_field.dart | Reusable text field with password toggle | auth pages, add_location |
| lib/shared/widgets/feedback/cached_avatar.dart | CircleAvatar with image/initials fallback | general use |
| lib/shared/widgets/glass_container.dart | Glassmorphism container | drawers, bottom sheets |

### Root
| Path | Responsibility |
|---|---|
| lib/main.dart | App entry, AuthWrapper, MultiBlocProvider, routes |
| lib/firebase_options.dart | Firebase project configuration |
| pubspec.yaml | All dependencies |
| analysis_options.yaml | Lint configuration |

---

## drift_driver

### Core
| Path | Responsibility |
|---|---|
| lib/core/di/driver_injection.dart | All driver DI registrations |
| lib/core/network/driver_http_client.dart | HTTP client for driver app |
| lib/core/theme/driver_app_theme.dart | Dark/Light ThemeData for driver |
| lib/core/theme/driver_theme_cubit.dart | Theme toggle with persistence |

### Auth Feature
| Path | Responsibility |
|---|---|
| lib/features/auth/data/datasources/driver_auth_datasource.dart | Firebase Auth + drivers Firestore collection |
| lib/features/auth/data/repositories/driver_auth_repository_impl.dart | Either wrapper + error mapping |
| lib/features/auth/domain/repositories/driver_auth_repository.dart | Abstract contract |
| lib/features/auth/domain/usecases/driver_sign_in_usecase.dart | Sign in |
| lib/features/auth/domain/usecases/driver_register_usecase.dart | Register with vehicle info |
| lib/features/auth/domain/usecases/driver_complete_profile_usecase.dart | Complete profile for existing auth users |
| lib/features/auth/domain/usecases/driver_sign_out_usecase.dart | Sign out + Firestore offline update |
| lib/features/auth/domain/usecases/driver_forgot_password_usecase.dart | Password reset email |
| lib/features/auth/presentation/cubit/driver_auth_cubit.dart | Auth state + needs-profile detection |
| lib/features/auth/presentation/cubit/driver_auth_state.dart | Initial/Loading/Success/NeedsProfile/Fail/SignedOut |
| lib/features/auth/presentation/cubit/forgot_pass_cubit.dart | Password reset state |
| lib/features/auth/presentation/cubit/forgot_pass_state.dart | Initial/Loading/Sent/Fail |
| lib/features/auth/presentation/pages/driver_signin_page.dart | Sign in form |
| lib/features/auth/presentation/pages/driver_register_page.dart | Registration form with vehicle fields |
| lib/features/auth/presentation/pages/complete_profile_page.dart | Vehicle details for existing users |
| lib/features/auth/presentation/pages/driver_forgot_pass_page.dart | Password reset form |
| lib/features/auth/presentation/widgets/driver_custom_button.dart | Styled button |
| lib/features/auth/presentation/widgets/driver_custom_text_form_field.dart | Styled text field |
| lib/features/auth/presentation/widgets/driver_glass_cont.dart | Glass container for auth forms |

### Home Feature
| Path | Responsibility |
|---|---|
| lib/features/home/data/datasources/driver_firestore_datasource.dart | All Firestore ops: online/offline, requests stream, accept transaction, trip lifecycle |
| lib/features/home/data/repositories/driver_home_repository_impl.dart | Delegates to datasource |
| lib/features/home/data/services/driver_route_result.dart | DriverRouteResult + PolylineDecoder |
| lib/features/home/data/services/driver_routing_service.dart | OSRM route + fallback |
| lib/features/home/domain/entities/active_trip_model.dart | Active trip with all fields + copyWith |
| lib/features/home/domain/entities/driver_model.dart | Driver Firestore model |
| lib/features/home/domain/entities/ride_request_model.dart | Ride request from Firestore |
| lib/features/home/domain/repositories/driver_home_repository.dart | Abstract contract for all home ops |
| lib/features/home/presentation/cubit/driver_status_cubit.dart | Online/offline toggle + GPS stream |
| lib/features/home/presentation/cubit/driver_status_state.dart | Initial/Loading/Online/Offline/Error |
| lib/features/home/presentation/cubit/ride_requests_cubit.dart | Pending requests stream + 15km filter |
| lib/features/home/presentation/cubit/ride_requests_state.dart | Initial/Loading/Loaded/Empty/Error |
| lib/features/home/presentation/cubit/active_trip_cubit.dart | Trip acceptance + lifecycle management |
| lib/features/home/presentation/cubit/active_trip_state.dart | Initial/Accepting/Active/Completed/Cancelled/Error |
| lib/features/home/presentation/pages/driver_home_page.dart | Main driver screen |
| lib/features/home/presentation/widgets/active_trip_sheet.dart | Trip lifecycle buttons + status banner |
| lib/features/home/presentation/widgets/driver_about_dialog.dart | About dialog |
| lib/features/home/presentation/widgets/driver_custom_button_home.dart | Styled button for home feature |
| lib/features/home/presentation/widgets/driver_custom_drawer.dart | End drawer |
| lib/features/home/presentation/widgets/driver_drawer_list_item.dart | Drawer row |
| lib/features/home/presentation/widgets/driver_fab_btn.dart | Map FAB buttons |
| lib/features/home/presentation/widgets/driver_glass_cont_home.dart | Glass container for home |
| lib/features/home/presentation/widgets/driver_logout_handler.dart | Logout confirm + Firestore offline update |
| lib/features/home/presentation/widgets/driver_map_markers.dart | UserLocationMarker, DestinationMarker, DriverMarker (green pulsing) |
| lib/features/home/presentation/widgets/driver_status_toggle.dart | Animated online/offline switch |
| lib/features/home/presentation/widgets/ride_request_card.dart | Incoming request card with accept/decline |

### Earnings Feature
| Path | Responsibility |
|---|---|
| lib/features/earnings/data/datasources/earnings_datasource.dart | Firestore streams for driver stats + completed trips |
| lib/features/earnings/data/repositories/earnings_repository_impl.dart | Delegates to datasource |
| lib/features/earnings/domain/repositories/earnings_repository.dart | Abstract contract |
| lib/features/earnings/presentation/cubit/earnings_cubit.dart | Dual Firestore stream management |
| lib/features/earnings/presentation/cubit/earnings_state.dart | Initial/Loading/Loaded/Error |
| lib/features/earnings/presentation/pages/earnings_page.dart | Stats header + trip history list |

### Profile Feature
| Path | Responsibility |
|---|---|
| lib/features/profile/data/datasources/driver_profile_datasource.dart | Firebase Auth + Firestore + ImgBB |
| lib/features/profile/data/repositories/driver_profile_repository_impl.dart | Either wrapper |
| lib/features/profile/domain/repositories/driver_profile_repository.dart | Abstract contract |
| lib/features/profile/presentation/cubit/driver_profile_cubit.dart | Name/photo state |
| lib/features/profile/presentation/cubit/driver_profile_state.dart | Initial/Updating/Success/Error |
| lib/features/profile/presentation/widgets/driver_build_name_section.dart | Inline name editor |
| lib/features/profile/presentation/widgets/driver_build_profile_pic.dart | Avatar with camera button |
| lib/features/profile/presentation/widgets/driver_show_user_info.dart | Profile section for drawer |

### Shared
| Path | Responsibility |
|---|---|
| lib/shared/services/driver_image_upload_service.dart | ImgBB CDN upload |
| lib/shared/services/driver_location_service.dart | Geolocator wrapper for driver |

### Root
| Path | Responsibility |
|---|---|
| lib/main.dart | App entry, _DriverAuthWrapper, MultiBlocProvider, routes |
| lib/firebase_options.dart | Firebase project configuration |
| pubspec.yaml | All dependencies |
| analysis_options.yaml | Lint configuration |
