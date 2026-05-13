import 'package:flutter/material.dart';

class CardModel {
  final String id;
  final String title;
  final double price;
  final String type;
  final IconData icon;

  CardModel({
    required this.id,
    required this.title,
    required this.price,
    required this.type,
    required this.icon,
  });
}
