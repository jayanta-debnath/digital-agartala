import 'package:flutter/material.dart';

class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    double size = 150.0;

    return Stack(
      children: [
        ModalBarrier(color: Colors.black.withOpacity(0.5), dismissible: false),
        Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              SizedBox(
                width: size,
                height: size,
                child: ClipOval(
                  child: Image.asset(
                    "assets/images/logo.png",
                    package: 'common',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
