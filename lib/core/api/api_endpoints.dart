class ApiEndpoints {
  ApiEndpoints._();

  static const String baseurl = "http://3.111.20.58/api/";

  //====================Auth====================

  //request-otp
  static const String requestOtp = "v1/customer/auth/otp/request";

  //verify-otp
  static const String verifyOtp = "v1/customer/auth/otp/verify";

  //refresh-token
  static const String refreshToken = "v1/customer/auth/token/refresh";

  //update-name
  static const String updateName = "v1/customer/auth/profile";

  //get-profile
  static const String getProfile = "v1/customer/auth/profile";

  //logout (body: {refresh_token, fcm_token?}) — fcm_token is this phone's Firebase token; the server
  //stops push to this device as part of the logout
  static const String logout = "v1/customer/auth/logout";

  //====================Notifications====================

  //register this device for push (POST). Unregistering happens through logout.
  static const String notificationDevices = "v1/customer/notifications/devices";

  //list (GET, paginated) ; + "/{notification_id}/read" (PATCH) marks one read
  static const String notifications = "v1/customer/notifications";

  //badge count
  static const String notificationsUnreadCount = "v1/customer/notifications/unread-count";

  //mark every notification read
  static const String notificationsReadAll = "v1/customer/notifications/read-all";

  //====================Uplaod====================

  static const String upload = "v1/uploads";

  static const String deleteUpload = "v1/uploads/";

  //====================Business Details====================
  static const String getBusinessDetails = "v1/customer/businesses";

  //====================Cart====================
  static const String addToCart = "v1/customer/cart/items";

  static const String getCartItems = "v1/customer/cart";

  static const String removeCartItem = "v1/customer/cart/items";

  //====================Slots====================
  static const String getSlots = "v1/customer/businesses";

  //====================Bookings====================
  static const String getBookingsList = "v1/customer/bookings";

  static const String createBooking = "v1/customer/bookings";

  // + "/{booking_id}"
  static const String getBookingDetails = "v1/customer/bookings";

  // + "/{booking_id}/slots"
  static const String getRescheduleSlots = "v1/customer/bookings";

  // + "/{booking_id}/reschedule"
  static const String rescheduleBooking = "v1/customer/bookings";

  // + "/{booking_id}/cancel"
  static const String cancelBooking = "v1/customer/bookings";

  //====================Promo Code====================
  static const String getPromoCodes = "v1/customer/cart/promos";
  static const String applyPromoCode = "v1/customer/cart/promo";
  static const String removePromoCode = "v1/customer/cart/promo";

  //====================Businesses====================
  static const String getBusinesses = "v1/customer/businesses";

  //====================Categories====================
  static const String getCategories = "v1/categories";

  //====================Home====================
  static const String customerHome = "v1/customer/home";

  //====================Favorites====================
  static const String favorites = "v1/customer/favorites";

  //====================Search====================
  static const String searchQuickFilters = "v1/customer/search/quick-filters";

  static const String search = "v1/customer/search";

  static const String searchServices = "v1/customer/search/services";
}
