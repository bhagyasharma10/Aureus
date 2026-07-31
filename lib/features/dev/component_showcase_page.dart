import 'package:flutter/material.dart';

import '../../shared/components/buttons/aureus_button.dart';
import '../../shared/components/cards/aureus_card.dart';
import '../../shared/components/text_fields/aureus_text_field.dart';

class ComponentShowcasePage extends StatelessWidget {
  const ComponentShowcasePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Aureus Design System"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [

          const Text(
            "Buttons",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          AureusButton(
            label: "Primary Button",
            onPressed: () {},
          ),

          const SizedBox(height: 24),

          const Text(
            "Cards",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          const AureusCard(
            child: Text(
              "This is Aureus Card.",
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            "Text Fields",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          const AureusTextField(
            label: "Email",
            hint: "Enter email",
          ),
        ],
      ),
    );
  }
}