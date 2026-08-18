import 'package:flutter/material.dart';

const List<Color> cardColors = [
  Color(0xFFFFF59D), // žuta
  Color(0xFFF8BBD0), // roze
  Color(0xFFEF9A9A), // crvena
  Color(0xFF90CAF9), // svetlo plava
  Color(0xFFA5D6A7), // zelena
  Color(0xFFCE93D8), // ljubičasta
  Color(0xFFFFCC80), // narandžasta
  Color(0xFF80CBC4), // teal
];

const double cardWidth = 290;
const double cardHeight = 260;
const double minCardWidth = 220;
const double minCardHeight = 180;
const double maxCardWidth = 520;
const double maxCardHeight = 480;
const double cardSpacing = 16;
const double canvasWidth = 2400;
const double canvasHeight = 1600;

const double kButtonRadius = 8;

ButtonStyle withStandardRadius(ButtonStyle style) {
  return style.copyWith(
    shape: MaterialStateProperty.all(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(kButtonRadius)),
    ),
  );
}