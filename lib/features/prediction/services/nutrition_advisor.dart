import '../../../models/prediction_models.dart';

/// Rencana rekomendasi makan & gaya hidup edukatif berbasis panduan
/// PERKENI (Konsensus Pengelolaan Diabetes Indonesia) & ADA Plate Method.
class MealPlanItem {
  final String slot;
  final String menu;
  final String reason;

  const MealPlanItem({
    required this.slot,
    required this.menu,
    required this.reason,
  });
}

class NutritionPlan {
  final String focusTitle;
  final String summary;
  final List<MealPlanItem> meals;
  final List<String> avoidList;

  const NutritionPlan({
    required this.focusTitle,
    required this.summary,
    required this.meals,
    required this.avoidList,
  });
}

class NutritionAdvisor {
  NutritionAdvisor._();

  /// Menghasilkan panduan makan adaptif berdasarkan kategori risiko & faktor SHAP teratas.
  static NutritionPlan build(PredictionResult result) {
    final topFeature = result.shapBreakdown.isNotEmpty
        ? result.shapBreakdown.first.feature.toLowerCase()
        : '';
    final isHigh = result.category.toLowerCase().contains('tinggi');
    final isMed = result.category.toLowerCase().contains('sedang');

    if (topFeature.contains('hypertension') || topFeature.contains('heart')) {
      return const NutritionPlan(
        focusTitle: 'Pola Makan Rendah Garam & Ramah Jantung (DASH + Rendah GI)',
        summary:
            'Fokus menjaga tekanan darah sekaligus menstabilkan lonjakan gula darah dengan metode Piring T (½ sayur, ¼ protein, ¼ karbohidrat kompleks).',
        meals: [
          MealPlanItem(
            slot: 'Sarapan (07:00)',
            menu: 'Oatmeal tanpa gula + 1 butir telur rebus + potongan apel',
            reason: 'Serat larut membantu menahan penyerapan glukosa dan kolesterol.',
          ),
          MealPlanItem(
            slot: 'Makan Siang (12:30)',
            menu: 'Nasi merah ¾ porsi + ikan kembung/patin bakar + sayur bayam bening',
            reason: 'Omega-3 mendukung kesehatan pembuluh darah dengan natrium rendah.',
          ),
          MealPlanItem(
            slot: 'Makan Malam (18:30)',
            menu: 'Pepes tahu/tempe + tumis brokoli & wortel sedikit minyak zaitun',
            reason: 'Protein nabati ringan dengan beban glikemik malam hari rendah.',
          ),
        ],
        avoidList: [
          'Makanan tinggi natrium (ikan asin, mi instan, saus kemasan berlebih)',
          'Minuman manis kemasan, teh/kopi bergula tinggi',
        ],
      );
    }

    if (isHigh || isMed || topFeature.contains('glucose') || topFeature.contains('hba1c')) {
      return const NutritionPlan(
        focusTitle: 'Kontrol Indeks Glikemik & Porsi Piring T (PERKENI)',
        summary:
            'Gunakan prinsip ½ piring sayuran non-tepung, ¼ protein tanpa lemak, dan ¼ karbohidrat kompleks untuk mencegah lonjakan gula darah pasca makan.',
        meals: [
          MealPlanItem(
            slot: 'Sarapan (07:00)',
            menu: '2 butir telur rebus/orak-arik + 1 lembar roti gandum + tomat & timun',
            reason: 'Tinggi protein & serat sehingga gula darah pagi naik sangat perlahan.',
          ),
          MealPlanItem(
            slot: 'Makan Siang (12:30)',
            menu: 'Nasi merah/shirataki 100g + dada ayam panggang + lalapan & sayur asem',
            reason: 'Indeks glikemik jauh lebih rendah dibanding nasi putih porsi besar.',
          ),
          MealPlanItem(
            slot: 'Camilan Sore (16:00)',
            menu: 'Segenggam kacang almond/edamame rebus atau buah jambu/pir',
            reason: 'Menjaga rasa kenyang tanpa memicu lonjakan insulin.',
          ),
          MealPlanItem(
            slot: 'Makan Malam (18:30)',
            menu: 'Sup tahu & sayuran hijau + tempe panggang (hindari makan berat >20:00)',
            reason: 'Membantu kadar glukosa puasa keesokan pagi lebih terkendali.',
          ),
        ],
        avoidList: [
          'Minuman berpemanis (boba, soda, kopi susu gula aren, jus kemasan)',
          'Gorengan bertepung tebal, kue manis, dan nasi putih porsi berlebih',
        ],
      );
    }

    return const NutritionPlan(
      focusTitle: 'Pola Makan Seimbang & Pencegahan Metabolik',
      summary:
          'Pertahankan kestabilan energi harian dengan porsi seimbang, cukup air putih (≥2 liter/hari), dan aktivitas fisik 150 menit/minggu.',
      meals: [
        MealPlanItem(
          slot: 'Sarapan (07:30)',
          menu: 'Telur dadar sayur + buah potong segar + teh tawar hangat',
          reason: 'Menjaga fokus pagi tanpa lonjakan gula cepat.',
        ),
        MealPlanItem(
          slot: 'Makan Siang (12:30)',
          menu: 'Nasi secukupnya + ikan/ayam + tahu/tempe + 1 mangkuk sayur',
          reason: 'Komposisi makronutrien lengkap sesuai pedoman Isi Piringku.',
        ),
        MealPlanItem(
          slot: 'Makan Malam (19:00)',
          menu: 'Capcay sayur + lauk protein kukus/panggang',
          reason: 'Ringan dicerna dan mendukung kualitas tidur malam.',
        ),
      ],
      avoidList: [
        'Konsumsi gula tambahan melebihi 4 sendok makan per hari (batas Kemenkes)',
        'Makan larut malam kurang dari 2 jam sebelum tidur',
      ],
    );
  }
}
