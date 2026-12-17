/// Immutable presentation state for adding a new user.
class HomeState {
  const HomeState({
    this.isAddingUser = false,
    this.addUserErrorMessage,
  });

  final bool isAddingUser;
  final String? addUserErrorMessage;

  HomeState copyWith({
    bool? isAddingUser,
    String? addUserErrorMessage,
    bool clearAddUserError = false,
  }) {
    return HomeState(
      isAddingUser: isAddingUser ?? this.isAddingUser,
      addUserErrorMessage: clearAddUserError
          ? null
          : (addUserErrorMessage ?? this.addUserErrorMessage),
    );
  }
}
