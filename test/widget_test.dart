// ignore_for_file: unused_import

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:gallery/pages/gallery_page.dart';

void main() {
  testWidgets('App should load GalleryPage', (WidgetTester tester) async {
    // Bangun aplikasi utama
    await tester.pumpWidget(GetMaterialApp(home: GalleryPage()));

    // Pastikan teks "Galeri Foto" muncul di AppBar
    expect(find.text('Galeri Foto'), findsOneWidget);
  });
}
