enum LoadStatus {
  initial,
  loading,
  success,
  failure;

  bool get isInitial => this == LoadStatus.initial;
  bool get isLoading => this == LoadStatus.loading;
  bool get isSuccess => this == LoadStatus.success;
  bool get isFailure => this == LoadStatus.failure;
}

enum SubmitStatus {
  idle,
  submitting,
  success,
  failure;

  bool get isIdle => this == SubmitStatus.idle;
  bool get isSubmitting => this == SubmitStatus.submitting;
  bool get isSuccess => this == SubmitStatus.success;
  bool get isFailure => this == SubmitStatus.failure;
}
