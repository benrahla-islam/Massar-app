import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/onboarding_provider.dart';
import '../models/ai_result_model.dart';
import 'package:http/http.dart' as http;

class AiResourceService {
  final Ref _ref;

  AiResourceService(this._ref);

  Future<AiResultPayload> getResources() async {
    // Attempt actual integration in the future:
    // final response = await http.get(Uri.parse('https://massar.onrender.com/api/v1/ai/result/{job_id}'));
    
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 600));

    // Get current onboarding profile
    final profile = _ref.read(onboardingProvider);
    final major = (profile.currentMajor ?? '').toLowerCase();
    
    final isCpst = major.contains('cpst') || major.contains('prepa');

    // Default categories
    List<Map<String, dynamic>> categories = [
      {
        "category": "أدوات", // tools
        "resources": [
          {
            "name": "Git & GitHub للمبتدئين",
            "type": "video",
            "url": "https://www.youtube.com",
            "language": "arabic",
            "cost": "free",
            "description": "تعلم التحكم في الإصدار وإدارة المشاريع البرمجية باستخدام Git وGitHub بشكل احترافي.",
            "best_for": "practice"
          },
        ]
      },
      {
        "category": "مهارات", // skills
        "resources": [
          {
            "name": "تحسين اللغة الإنجليزية",
            "type": "course",
            "url": "https://www.duolingo.com",
            "language": "english",
            "cost": "free",
            "description": "برنامج يومي لتحسين لغتك الإنجليزية مع تركيز على اللغة التقنية والمهنية.",
            "best_for": "reading"
          }
        ]
      }
    ];

    // Inject CPST resources conditionally based on weak subjects
    if (isCpst) {
      final weakSubjects = profile.weakSubjects;
      List<Map<String, dynamic>> cpstItems = [];

      if (weakSubjects.contains('maths') || weakSubjects.contains('math')) {
        cpstItems.add({
          "name": "Math 1 (2021/2022) by Sami Barrasi",
          "type": "video",
          "url": "https://www.youtube.com/playlist?list=PLk54S1Fm2P9X2n0sK6B1cO9qM_5dEaXXk",
          "language": "french",
          "cost": "free",
          "description": "Recommended for your weakness in Math. Comprehensive S1 playlist.",
          "best_for": "visual"
        });
      }

      if (weakSubjects.contains('physics') || weakSubjects.contains('physique')) {
        cpstItems.add({
          "name": "Physique 1 (Mécanique) avec Islem",
          "type": "video",
          "url": "https://www.youtube.com/playlist?list=PLxU3jO0P2G3X_Y12E5mN8qO_u4xT2F8aD",
          "language": "french",
          "cost": "free",
          "description": "Explications détaillées de mécanique du point pour Prépa.",
          "best_for": "visual"
        });
      }

      if (cpstItems.isEmpty) {
        // Genral CPST resource
        cpstItems.add({
          "name": "CPST ENP - Google Drive Central",
          "type": "drive",
          "url": "https://drive.google.com/drive/folders/dummy",
          "language": "french",
          "cost": "free",
          "description": "Sujets, TDs et Cours des années précédentes de l'Ecole Nationale Polytechnique.",
          "best_for": "reading"
        });
      }

      categories.insert(0, {
        "category": "CPST Resources",
        "resources": cpstItems
      });
    }

    final mockResponse = {
      "resources": {
        "categories": categories
      },
      "filters": {
        "is_cpst": isCpst,
        "language": "french",
        "free_only": true
      }
    };

    return AiResultPayload.fromJson(mockResponse);
  }
}

final aiResourceServiceProvider = Provider<AiResourceService>((ref) {
  return AiResourceService(ref);
});
