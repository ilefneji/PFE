enum Method { get, post, put, delete, patch }

enum SnackBarType { error, success, info, warning }

enum DataStatus { untreated, compliant, nonCompliant }

class DataStatusUtils {
  // Static method to map string to enum
  static DataStatus? fromStringToDataStatus(String status) {
    switch (status) {
      case 'notTraited':
        return DataStatus.untreated;
      case 'conforme':
        return DataStatus.compliant;
      case 'notConforme':
        return DataStatus.nonCompliant;
      default:
        return null; // Return null for unmatched strings
    }
  }
  // Static method to map enum to string
  static String? fromDataStatusToString(DataStatus status) {
    switch (status) {
      case DataStatus.untreated:
        return 'notTraited';
      case DataStatus.compliant:
        return 'conforme';
      case DataStatus.nonCompliant:
        return 'notConforme';
      default:
        return null; // Return null for unmatched enum values
    }
  }
}