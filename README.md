# Flutter Auth System

A Flutter authentication app using `flutter_bloc`, `dio`, and `flutter_secure_storage` with a clean layered structure (`presentation -> bloc -> domain -> data -> network`).

## Overview

This project implements:
- Login
- Signup
- Fetch profile (authorized endpoint)
- Persistent auth session with secure token storage
- Optional "Remember me" credentials storage
- Logout with conditional credential cleanup

The app starts by checking if an `access_token` exists in secure storage.  
If a token is found, it fetches profile data and opens the profile screen; otherwise, it opens login.

## Tech Stack

- Flutter (SDK `^3.10.4`)
- `flutter_bloc` for state management
- `equatable` for value equality
- `dio` for networking
- `flutter_secure_storage` for token/credential storage
- `email_validator` for email validation

## Project Structure

```text
lib/
  main.dart
  bloc/
    auth_bloc.dart
    auth_event.dart
    auth_state.dart
  core/
    constants.dart
    validators.dart
    error/
      server_exception.dart
      unauthorized_exception.dart
    network/
      api_endpoints.dart
      dio_client.dart
  data/
    datasource/
      auth_remote_datasource.dart
      auth_remote_datasource_impl.dart
    models/
      login_dto.dart
      signup_response_dto.dart
      user_dto.dart
    repositories/
      auth_repository_impl.dart
    services/
      auth_service.dart
  domain/
    entities/
      login.dart
      user.dart
      user_mapper.dart
    repository/
      auth_repository.dart
  presentation/
    landing_page.dart
    login_screen.dart
    signup_screen.dart
    profile_screen.dart
    widget/
      login_form_widget.dart
      signup_form_widget.dart
```

## Architecture Notes

- `main.dart`: wires dependencies manually (storage, dio client, datasource, repository, bloc).
- `AuthBloc`: handles app bootstrap, login, signup, profile fetch, and logout.
- `DioClient`: injects `Authorization: Bearer <token>` automatically for requests when token exists.
- `AuthRepositoryImpl`: coordinates datasource and secure storage behavior.
- `AuthRemoteDataSourceImpl`: converts backend responses into DTOs and throws typed exceptions.

## Auth State Flow

- `AppStartEvent`
  - Reads `access_token`.
  - If missing -> `AuthUnauthenticatedState`.
  - If present -> requests profile:
    - success -> `FetchProfileState`
    - failure -> token cleared, `AuthUnauthenticatedState`

- `LoginEvent`
  - Calls login API.
  - On success stores token, optional remembered credentials, emits `AuthAuthenticatedState`.
  - UI then triggers profile fetch from `ProfileScreen.initState()`.

- `SignupEvent`
  - Calls signup API.
  - On success emits `SignupSuccessState` (and stores token only if backend includes one).

- `LogoutEvent`
  - Removes `access_token`.
  - If remember-me is disabled, also removes remembered email/password keys.

## Secure Storage Keys

- `access_token`
- `remember_me` (`"true"` / `"false"`)
- `remembered_email`
- `remembered_password`

## API Configuration

Base URL is defined in:
- `lib/core/network/api_endpoints.dart`

Current value:
- `http://192.168.1.2:3000/`

Update this according to your backend host/device setup.

### Endpoints Used

- `POST auth/login`
- `POST auth/signup`
- `GET auth/profile`

## Expected API Response Shapes

### Login

Expected token field:
- `access_token`

Example:

```json
{
  "message": "Login successful",
  "access_token": "<jwt-token>"
}
```

### Signup

Supported payload patterns:
- user data in `data`
- or in `user`
- or root-level fields

Optional token fields:
- `access_token` or `accessToken`

Example:

```json
{
  "message": "Signup successful",
  "access_token": "<optional-jwt>",
  "data": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    "role": "user"
  }
}
```

### Profile

Expected:

```json
{
  "id": 1,
  "name": "John Doe",
  "email": "john@example.com",
  "role": "user"
}
```

## Setup and Run

1. Install Flutter (matching Dart SDK compatibility).
2. Configure backend base URL in `lib/core/network/api_endpoints.dart`.
3. Install dependencies:

```bash
flutter pub get
```

4. Run:

```bash
flutter run
```

## Validation Rules

- Email: required + valid email format (`email_validator`)
- Password: required + minimum 6 characters
- Signup confirm password must match password

## UX Behavior

- Login and signup show loading indicators while submitting.
- Backend errors surface as `SnackBar` messages.
- Profile shows user initials, name, and email.
- After successful signup, form clears and returns to previous screen.

## Important Notes

- This project currently stores remembered password in secure storage for convenience.
- If you do not want password persistence, remove `remembered_password` storage logic from:
  - `lib/data/repositories/auth_repository_impl.dart`
  - `lib/presentation/widget/login_form_widget.dart`
- `lib/core/constants.dart` and `lib/data/services/auth_service.dart` are currently placeholders.

## This needs improvement (I will add it in the future)

- Add Common Response model and Error model(When received from api).
- Add Common Error UI(if needed).
- Add dependency injection where required.
- Add unit tests for bloc, repository, and datasource.
- Add integration tests for auth flow.
- Add token refresh handling and interceptor retry logic.
- Add stronger password policy and optional visibility toggle.
- Encrypt/avoid storing remembered password depending on security requirements.
