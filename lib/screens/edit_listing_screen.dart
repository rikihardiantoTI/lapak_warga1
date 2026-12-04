import 'package:flutter/material.dart';

import '../models/lapak_model.dart';
import 'lapak_form_screen.dart';

class EditListingScreen extends StatelessWidget {
  const EditListingScreen({super.key, required this.item});

  final LapakItem item;

  @override
  Widget build(BuildContext context) => LapakFormScreen(initialItem: item);
}
