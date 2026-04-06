class ApiEndpoints {
  ApiEndpoints._();

  static const String presignedUrlLambda = String.fromEnvironment(
    'PRESIGNED_URL_LAMBDA',
    defaultValue:
        'https://example.execute-api.region.amazonaws.com/prod/get-presigned-url',
  );
}
