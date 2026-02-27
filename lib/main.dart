import 'package:flutter/material.dart';
import 'package:flutter_auth_system/bloc/auth_bloc.dart';
import 'package:flutter_auth_system/bloc/auth_event.dart';
import 'package:flutter_auth_system/core/network/dio_client.dart';
import 'package:flutter_auth_system/data/datasource/auth_remote_datasource_impl.dart';
import 'package:flutter_auth_system/data/repositories/auth_repository_impl.dart';
import 'package:flutter_auth_system/domain/repository/auth_repository.dart';
import 'package:flutter_auth_system/presentation/landing_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

void main() {
  final storage = FlutterSecureStorage();
  final dioClient = DioClient(storage);
  final remoteDataSource = AuthRemoteDataSourceImpl(dioClient.dio);
  final authRepository = AuthRepositoryImpl(remoteDataSource, storage);
  runApp(MyApp(repository: authRepository));
}

class MyApp extends StatelessWidget {
  final AuthRepository repository;

  const MyApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(repository)..add(AppStartEvent()),
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LandingPage(),
      ),
    );
  }
}
