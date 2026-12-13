import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowpedia_3009/main.dart';

void main() {
  testWidgets('Beranda menampilkan logo Glowpedia dengan animasi masuk',
      (tester) async {
    await tester.pumpWidget(const GlowpediaApp());

    // logo dari aset tampil di banner beranda.
    final logo = find.byType(Image);
    expect(logo, findsOneWidget);
    final image = tester.widget<Image>(logo);
    expect(image.image, isA<AssetImage>());
    expect(
      (image.image as AssetImage).assetName,
      'assets/images/glowpedia_logo.png',
    );

    // Animasi masuk berjalan sekali lalu selesai (tidak menggantung).
    expect(find.byType(TweenAnimationBuilder<double>), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Your Makeup & Skincare Companion'), findsOneWidget);
  });

  testWidgets('Tema terang dan gelap memakai font Poppins', (tester) async {
    await tester.pumpWidget(const GlowpediaApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.textTheme.bodyMedium?.fontFamily, 'Poppins');
    expect(app.darkTheme?.textTheme.bodyMedium?.fontFamily, 'Poppins');
  });

  test('Aset logo dan font Poppins terdaftar di bundle', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final logo = await rootBundle.load('assets/images/glowpedia_logo.png');
    expect(logo.lengthInBytes, greaterThan(0));
    for (final font in <String>[
      'assets/fonts/Poppins-Regular.ttf',
      'assets/fonts/Poppins-SemiBold.ttf',
      'assets/fonts/Poppins-Bold.ttf',
    ]) {
      final data = await rootBundle.load(font);
      expect(data.lengthInBytes, greaterThan(0), reason: font);
    }
  });
}
