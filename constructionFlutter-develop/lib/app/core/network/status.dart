/// Manage the status of error codes
class ErrorStatus {
  // Code of successful data
  static const int requestDataOk = 0;
  // The request is successful
  static const int success = 200;
  // The request is successfully created
  static const int created = 201;
  // The server access is forbidden
  static const int forbidden = 403;
  // The server access is unauthorized
  static const int badRequest = 400; // Changed from 403 to 401

  static const int unAuthorized = 401; // Changed from 403 to 401
  static const int notFound = 404;
  // Other errors
  static const int unknownError = 1000;
  // Network error
  static const int networkError = 1001;
  // Server connection error
  static const int socketError = 1002;
  // Internal Server error
  static const int serverError = 1003;
  // TIMEOUT_ERROR
  static const int timeoutError = 1004;
  // CANCEL_ERROR
  static const int cancelError = 1005;
  // PARSE_ERROR
  static const int parseError = 1006;
}
