class ApiResponse<T> {
  final bool success;
  final T? data;  // ✅ Nullable
  final String message;

  ApiResponse({
    required this.success,
    this.data,  // ✅ Optional
    required this.message,
  });

  // ✅ Fixed factory - handles your API structure
  factory ApiResponse.fromJson(
      Map<String, dynamic> json,
      T? Function(Map<String, dynamic> data) fromJsonData,
      ) {
    return ApiResponse<T>(
      success: json['status'] == 'success',  // ✅ Matches your API
      data: json['data'] != null ? fromJsonData(json['data']) : null,
      message: json['message'] ?? '',
    );
  }
}
