import 'package:flutter/material.dart';

class LoadingIndicator extends StatelessWidget {
  final String? text;
  const LoadingIndicator({super.key, this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            if (text != null) ...[const SizedBox(height: 8), Text(text!)],
          ],
        ),
      ),
    );
  }
}
