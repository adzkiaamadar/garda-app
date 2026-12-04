
import 'package:flutter/material.dart';

class GardaLogoHeader extends StatelessWidget {
  const GardaLogoHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/garda_login.png',
          width: 100,
          height: 120,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 10),
        // Text(
        //   'Garda',
        //   style: TextStyle(
        //     color: Theme.of(context).colorScheme.onSurface,
        //     fontSize: 24,
        //     fontWeight: FontWeight.w700,
        //     letterSpacing: -0.5,
        //   ),
        // ),
      ],
    );
  }
}
