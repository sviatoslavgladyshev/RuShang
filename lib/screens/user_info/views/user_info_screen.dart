import 'package:flutter/material.dart';
import 'package:shop/constants.dart';

class UserInfoScreen extends StatelessWidget {
  const UserInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Редактировать профиль"),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 50,
                child: Icon(Icons.person, size: 50),
              ),
              const SizedBox(height: defaultPadding),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Имя",
                  hintText: "Введите ваше имя",
                ),
              ),
              const SizedBox(height: defaultPadding),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Email",
                  hintText: "Введите ваш email",
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Сохранить"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
