import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'locale_service.dart';
import 'native_bridge.dart';

enum PrayerCalcMethod {
  karachi,
  mwl,
  ummAlQura,
  isna,
  egypt,
}

class PrayerMethodSpec {
  final PrayerCalcMethod method;
  final String nameBn;
  final String shortBn;
  final double fajrAngle;
  final double ishaAngle;
  final int ishaMinutesAfterMaghrib; // >0 overrides ishaAngle (e.g. Umm al-Qura 90m)

  const PrayerMethodSpec({
    required this.method,
    required this.nameBn,
    required this.shortBn,
    required this.fajrAngle,
    required this.ishaAngle,
    this.ishaMinutesAfterMaghrib = 0,
  });
}

class WorldPrayerCity {
  final String id;
  final String cityBn;
  final String cityEn;
  final String countryBn;
  final String regionBn;
  final double lat;
  final double lon;
  final double utcOffsetHours;
  final String ianaZone;
  final PrayerCalcMethod recommendedMethod;
  final bool supportsDst;

  const WorldPrayerCity({
    required this.id,
    required this.cityBn,
    required this.cityEn,
    required this.countryBn,
    required this.regionBn,
    required this.lat,
    required this.lon,
    required this.utcOffsetHours,
    required this.ianaZone,
    required this.recommendedMethod,
    this.supportsDst = false,
  });

  String get displayLabelBn => QalbeLocaleService.isBengali ? '$cityBn, $countryBn' : '$cityEn ($ianaZone)';
  String get displayName => QalbeLocaleService.isBengali ? cityBn : cityEn;

  String get utcLabel {
    final sign = utcOffsetHours >= 0 ? '+' : '-';
    final absVal = utcOffsetHours.abs();
    final h = absVal.floor();
    final m = ((absVal - h) * 60).round();
    return m == 0
        ? 'UTC$sign${h.toString().padLeft(2, '0')}:00'
        : 'UTC$sign${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  String get utcShortLabel {
    final sign = utcOffsetHours >= 0 ? '+' : '-';
    final absVal = utcOffsetHours.abs();
    final h = absVal.floor();
    final m = ((absVal - h) * 60).round();
    return m == 0 ? 'UTC$sign$h' : 'UTC$sign$h:${m.toString().padLeft(2, '0')}';
  }
}

const Map<PrayerCalcMethod, PrayerMethodSpec> kPrayerMethodSpecs = {
  PrayerCalcMethod.karachi: PrayerMethodSpec(
    method: PrayerCalcMethod.karachi,
    nameBn: 'করাচি বিশ্ববিদ্যালয় (বাংলাদেশ ও দক্ষিণ এশিয়া)',
    shortBn: 'করাচি (১৮°/১৮°)',
    fajrAngle: 18.0,
    ishaAngle: 18.0,
  ),
  PrayerCalcMethod.mwl: PrayerMethodSpec(
    method: PrayerCalcMethod.mwl,
    nameBn: 'মুসলিম ওয়ার্ল্ড লিগ (MWL — ইউরোপ ও বিশ্বব্যাপী)',
    shortBn: 'MWL (১৮°/১৭°)',
    fajrAngle: 18.0,
    ishaAngle: 17.0,
  ),
  PrayerCalcMethod.ummAlQura: PrayerMethodSpec(
    method: PrayerCalcMethod.ummAlQura,
    nameBn: 'উম্মুল কুরা বিশ্ববিদ্যালয়, মক্কা (সৌদি আরব)',
    shortBn: 'উম্মুল কুরা (মক্কা)',
    fajrAngle: 18.5,
    ishaAngle: 18.0,
    ishaMinutesAfterMaghrib: 90,
  ),
  PrayerCalcMethod.isna: PrayerMethodSpec(
    method: PrayerCalcMethod.isna,
    nameBn: 'ISNA — উত্তর আমেরিকা (যুক্তরাষ্ট্র ও কানাডা)',
    shortBn: 'ISNA (১৫°/১৫°)',
    fajrAngle: 15.0,
    ishaAngle: 15.0,
  ),
  PrayerCalcMethod.egypt: PrayerMethodSpec(
    method: PrayerCalcMethod.egypt,
    nameBn: 'মিশরীয় জ্যোতির্বিজ্ঞান কর্তৃপক্ষ (আফ্রিকা ও মধ্যপ্রাচ্য)',
    shortBn: 'মিশর (১৯.৫°/১৭.৫°)',
    fajrAngle: 19.5,
    ishaAngle: 17.5,
  ),
};

/// ৬৫+ বিশ্ব শহর — আসল অক্ষাংশ, দ্রাঘিমাংশ ও IANA টাইমজোন সহ (১০০% অফলাইন জ্যোতির্বিজ্ঞান ইঞ্জিন)
const List<WorldPrayerCity> kWorldPrayerCities = [
  // Bangladesh — All 64 Districts
  WorldPrayerCity(id: 'bd_dhaka', cityBn: 'ঢাকা', cityEn: 'Dhaka', countryBn: 'বাংলাদেশ (ঢাকা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.8103, lon: 90.4125, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_chattogram', cityBn: 'চট্টগ্রাম', cityEn: 'Chattogram', countryBn: 'বাংলাদেশ (চট্টগ্রাম বিভাগ)', regionBn: 'বাংলাদেশ', lat: 22.3569, lon: 91.7832, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_sylhet', cityBn: 'সিলেট', cityEn: 'Sylhet', countryBn: 'বাংলাদেশ (সিলেট বিভাগ)', regionBn: 'বাংলাদেশ', lat: 24.8949, lon: 91.8687, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_rajshahi', cityBn: 'রাজশাহী', cityEn: 'Rajshahi', countryBn: 'বাংলাদেশ (রাজশাহী বিভাগ)', regionBn: 'বাংলাদেশ', lat: 24.3745, lon: 88.6042, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_khulna', cityBn: 'খুলনা', cityEn: 'Khulna', countryBn: 'বাংলাদেশ (খুলনা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 22.8456, lon: 89.5403, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_barishal', cityBn: 'বরিশাল', cityEn: 'Barishal', countryBn: 'বাংলাদেশ (বরিশাল বিভাগ)', regionBn: 'বাংলাদেশ', lat: 22.701, lon: 90.3535, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_rangpur', cityBn: 'রংপুর', cityEn: 'Rangpur', countryBn: 'বাংলাদেশ (রংপুর বিভাগ)', regionBn: 'বাংলাদেশ', lat: 25.7439, lon: 89.2752, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_mymensingh', cityBn: 'ময়মনসিংহ', cityEn: 'Mymensingh', countryBn: 'বাংলাদেশ (ময়মনসিংহ বিভাগ)', regionBn: 'বাংলাদেশ', lat: 24.7471, lon: 90.4203, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_gaibandha', cityBn: 'গাইবান্ধা', cityEn: 'Gaibandha', countryBn: 'বাংলাদেশ (রংপুর বিভাগ)', regionBn: 'বাংলাদেশ', lat: 25.3287, lon: 89.528, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_bogura', cityBn: 'বগুড়া', cityEn: 'Bogura', countryBn: 'বাংলাদেশ (রাজশাহী বিভাগ)', regionBn: 'বাংলাদেশ', lat: 24.8481, lon: 89.373, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_cumilla', cityBn: 'কুমিল্লা', cityEn: 'Cumilla', countryBn: 'বাংলাদেশ (চট্টগ্রাম বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.4607, lon: 91.1809, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_coxsbazar', cityBn: 'কক্সবাজার', cityEn: 'Cox\'s Bazar', countryBn: 'বাংলাদেশ (চট্টগ্রাম বিভাগ)', regionBn: 'বাংলাদেশ', lat: 21.4272, lon: 92.0058, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_gazipur', cityBn: 'গাজীপুর', cityEn: 'Gazipur', countryBn: 'বাংলাদেশ (ঢাকা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 24.0023, lon: 90.4264, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_narayanganj', cityBn: 'নারায়ণগঞ্জ', cityEn: 'Narayanganj', countryBn: 'বাংলাদেশ (ঢাকা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.6238, lon: 90.5, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_tangail', cityBn: 'টাঙ্গাইল', cityEn: 'Tangail', countryBn: 'বাংলাদেশ (ঢাকা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 24.2513, lon: 89.9167, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_narsingdi', cityBn: 'নরসিংদী', cityEn: 'Narsingdi', countryBn: 'বাংলাদেশ (ঢাকা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.9322, lon: 90.7154, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_kishoreganj', cityBn: 'কিশোরগঞ্জ', cityEn: 'Kishoreganj', countryBn: 'বাংলাদেশ (ঢাকা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 24.4449, lon: 90.7766, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_manikganj', cityBn: 'মানিকগঞ্জ', cityEn: 'Manikganj', countryBn: 'বাংলাদেশ (ঢাকা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.8617, lon: 90.0003, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_munshiganj', cityBn: 'মুন্সিগঞ্জ', cityEn: 'Munshiganj', countryBn: 'বাংলাদেশ (ঢাকা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.5422, lon: 90.5305, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_faridpur', cityBn: 'ফরিদপুর', cityEn: 'Faridpur', countryBn: 'বাংলাদেশ (ঢাকা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.6071, lon: 89.8429, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_gopalganj', cityBn: 'গোপালগঞ্জ', cityEn: 'Gopalganj', countryBn: 'বাংলাদেশ (ঢাকা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.0051, lon: 89.8266, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_madaripur', cityBn: 'মাদারীপুর', cityEn: 'Madaripur', countryBn: 'বাংলাদেশ (ঢাকা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.1641, lon: 90.1897, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_rajbari', cityBn: 'রাজবাড়ী', cityEn: 'Rajbari', countryBn: 'বাংলাদেশ (ঢাকা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.7574, lon: 89.6445, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_shariatpur', cityBn: 'শরীয়তপুর', cityEn: 'Shariatpur', countryBn: 'বাংলাদেশ (ঢাকা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.2423, lon: 90.4348, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_brahmanbaria', cityBn: 'ব্রাহ্মণবাড়িয়া', cityEn: 'Brahmanbaria', countryBn: 'বাংলাদেশ (চট্টগ্রাম বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.9571, lon: 91.1119, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_chandpur', cityBn: 'চাঁদপুর', cityEn: 'Chandpur', countryBn: 'বাংলাদেশ (চট্টগ্রাম বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.2333, lon: 90.6713, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_feni', cityBn: 'ফেনী', cityEn: 'Feni', countryBn: 'বাংলাদেশ (চট্টগ্রাম বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.0159, lon: 91.3976, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_noakhali', cityBn: 'নোয়াখালী', cityEn: 'Noakhali', countryBn: 'বাংলাদেশ (চট্টগ্রাম বিভাগ)', regionBn: 'বাংলাদেশ', lat: 22.8696, lon: 91.0994, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_lakshmipur', cityBn: 'লক্ষ্মীপুর', cityEn: 'Lakshmipur', countryBn: 'বাংলাদেশ (চট্টগ্রাম বিভাগ)', regionBn: 'বাংলাদেশ', lat: 22.9425, lon: 90.8412, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_bandarban', cityBn: 'বান্দরবান', cityEn: 'Bandarban', countryBn: 'বাংলাদেশ (চট্টগ্রাম বিভাগ)', regionBn: 'বাংলাদেশ', lat: 22.1953, lon: 92.2184, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_khagrachari', cityBn: 'খাগড়াছড়ি', cityEn: 'Khagrachari', countryBn: 'বাংলাদেশ (চট্টগ্রাম বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.1193, lon: 91.9847, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_rangamati', cityBn: 'রাঙ্গামাটি', cityEn: 'Rangamati', countryBn: 'বাংলাদেশ (চট্টগ্রাম বিভাগ)', regionBn: 'বাংলাদেশ', lat: 22.6533, lon: 92.1789, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_habiganj', cityBn: 'হবিগঞ্জ', cityEn: 'Habiganj', countryBn: 'বাংলাদেশ (সিলেট বিভাগ)', regionBn: 'বাংলাদেশ', lat: 24.3749, lon: 91.4155, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_moulvibazar', cityBn: 'মৌলভীবাজার', cityEn: 'Moulvibazar', countryBn: 'বাংলাদেশ (সিলেট বিভাগ)', regionBn: 'বাংলাদেশ', lat: 24.4829, lon: 91.7774, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_sunamganj', cityBn: 'সুনামগঞ্জ', cityEn: 'Sunamganj', countryBn: 'বাংলাদেশ (সিলেট বিভাগ)', regionBn: 'বাংলাদেশ', lat: 25.0658, lon: 91.395, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_pabna', cityBn: 'পাবনা', cityEn: 'Pabna', countryBn: 'বাংলাদেশ (রাজশাহী বিভাগ)', regionBn: 'বাংলাদেশ', lat: 24.0063, lon: 89.2372, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_sirajganj', cityBn: 'সিরাজগঞ্জ', cityEn: 'Sirajganj', countryBn: 'বাংলাদেশ (রাজশাহী বিভাগ)', regionBn: 'বাংলাদেশ', lat: 24.4534, lon: 89.7007, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_natore', cityBn: 'নাটোর', cityEn: 'Natore', countryBn: 'বাংলাদেশ (রাজশাহী বিভাগ)', regionBn: 'বাংলাদেশ', lat: 24.4206, lon: 89.0003, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_naogaon', cityBn: 'নওগাঁ', cityEn: 'Naogaon', countryBn: 'বাংলাদেশ (রাজশাহী বিভাগ)', regionBn: 'বাংলাদেশ', lat: 24.7936, lon: 88.9318, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_chapainawabganj', cityBn: 'চাঁপাইনবাবগঞ্জ', cityEn: 'Chapainawabganj', countryBn: 'বাংলাদেশ (রাজশাহী বিভাগ)', regionBn: 'বাংলাদেশ', lat: 24.5965, lon: 88.2775, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_joypurhat', cityBn: 'জয়পুরহাট', cityEn: 'Joypurhat', countryBn: 'বাংলাদেশ (রাজশাহী বিভাগ)', regionBn: 'বাংলাদেশ', lat: 25.0968, lon: 89.0227, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_jashore', cityBn: 'যশোর', cityEn: 'Jashore', countryBn: 'বাংলাদেশ (খুলনা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.1664, lon: 89.2081, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_satkhira', cityBn: 'সাতক্ষীরা', cityEn: 'Satkhira', countryBn: 'বাংলাদেশ (খুলনা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 22.7185, lon: 89.0705, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_bagerhat', cityBn: 'বাগেরহাট', cityEn: 'Bagerhat', countryBn: 'বাংলাদেশ (খুলনা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 22.6516, lon: 89.7859, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_kushtia', cityBn: 'কুষ্টিয়া', cityEn: 'Kushtia', countryBn: 'বাংলাদেশ (খুলনা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.9013, lon: 89.1205, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_jhenaidah', cityBn: 'ঝিনাইদহ', cityEn: 'Jhenaidah', countryBn: 'বাংলাদেশ (খুলনা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.5448, lon: 89.1539, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_magura', cityBn: 'মাগুরা', cityEn: 'Magura', countryBn: 'বাংলাদেশ (খুলনা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.4873, lon: 89.4199, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_narail', cityBn: 'নড়াইল', cityEn: 'Narail', countryBn: 'বাংলাদেশ (খুলনা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.1725, lon: 89.5127, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_chuadanga', cityBn: 'চুয়াডাঙ্গা', cityEn: 'Chuadanga', countryBn: 'বাংলাদেশ (খুলনা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.6402, lon: 88.8418, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_meherpur', cityBn: 'মেহেরপুর', cityEn: 'Meherpur', countryBn: 'বাংলাদেশ (খুলনা বিভাগ)', regionBn: 'বাংলাদেশ', lat: 23.7622, lon: 88.6318, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_bhola', cityBn: 'ভোলা', cityEn: 'Bhola', countryBn: 'বাংলাদেশ (বরিশাল বিভাগ)', regionBn: 'বাংলাদেশ', lat: 22.6859, lon: 90.6482, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_patuakhali', cityBn: 'পটুয়াখালী', cityEn: 'Patuakhali', countryBn: 'বাংলাদেশ (বরিশাল বিভাগ)', regionBn: 'বাংলাদেশ', lat: 22.3596, lon: 90.3299, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_pirojpur', cityBn: 'পিরোজপুর', cityEn: 'Pirojpur', countryBn: 'বাংলাদেশ (বরিশাল বিভাগ)', regionBn: 'বাংলাদেশ', lat: 22.5841, lon: 89.972, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_jhalokathi', cityBn: 'ঝালকাঠি', cityEn: 'Jhalokathi', countryBn: 'বাংলাদেশ (বরিশাল বিভাগ)', regionBn: 'বাংলাদেশ', lat: 22.6406, lon: 90.1987, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_barguna', cityBn: 'বরগুনা', cityEn: 'Barguna', countryBn: 'বাংলাদেশ (বরিশাল বিভাগ)', regionBn: 'বাংলাদেশ', lat: 22.1592, lon: 90.1256, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_dinajpur', cityBn: 'দিনাজপুর', cityEn: 'Dinajpur', countryBn: 'বাংলাদেশ (রংপুর বিভাগ)', regionBn: 'বাংলাদেশ', lat: 25.6217, lon: 88.6355, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_kurigram', cityBn: 'কুড়িগ্রাম', cityEn: 'Kurigram', countryBn: 'বাংলাদেশ (রংপুর বিভাগ)', regionBn: 'বাংলাদেশ', lat: 25.8054, lon: 89.6362, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_lalmonirhat', cityBn: 'লালমনিরহাট', cityEn: 'Lalmonirhat', countryBn: 'বাংলাদেশ (রংপুর বিভাগ)', regionBn: 'বাংলাদেশ', lat: 25.9923, lon: 89.2847, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_nilphamari', cityBn: 'নীলফামারী', cityEn: 'Nilphamari', countryBn: 'বাংলাদেশ (রংপুর বিভাগ)', regionBn: 'বাংলাদেশ', lat: 25.9318, lon: 88.856, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_panchagarh', cityBn: 'পঞ্চগড়', cityEn: 'Panchagarh', countryBn: 'বাংলাদেশ (রংপুর বিভাগ)', regionBn: 'বাংলাদেশ', lat: 26.3411, lon: 88.5542, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_thakurgaon', cityBn: 'ঠাকুরগাঁও', cityEn: 'Thakurgaon', countryBn: 'বাংলাদেশ (রংপুর বিভাগ)', regionBn: 'বাংলাদেশ', lat: 26.0337, lon: 88.4617, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_jamalpur', cityBn: 'জামালপুর', cityEn: 'Jamalpur', countryBn: 'বাংলাদেশ (ময়মনসিংহ বিভাগ)', regionBn: 'বাংলাদেশ', lat: 24.9375, lon: 89.9378, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_netrokona', cityBn: 'নেত্রকোনা', cityEn: 'Netrokona', countryBn: 'বাংলাদেশ (ময়মনসিংহ বিভাগ)', regionBn: 'বাংলাদেশ', lat: 24.8709, lon: 90.7279, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_sherpur', cityBn: 'শেরপুর', cityEn: 'Sherpur', countryBn: 'বাংলাদেশ (ময়মনসিংহ বিভাগ)', regionBn: 'বাংলাদেশ', lat: 25.0205, lon: 90.0153, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_cumilla', cityBn: 'কুমিল্লা', cityEn: 'Cumilla', countryBn: 'বাংলাদেশ', regionBn: 'বাংলাদেশ', lat: 23.4607, lon: 91.1809, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'bd_coxsbazar', cityBn: 'কক্সবাজার', cityEn: 'Coxs Bazar', countryBn: 'বাংলাদেশ', regionBn: 'বাংলাদেশ', lat: 21.4272, lon: 92.0058, utcOffsetHours: 6.0, ianaZone: 'Asia/Dhaka', recommendedMethod: PrayerCalcMethod.karachi),

  // Middle East
  WorldPrayerCity(id: 'sa_makkah', cityBn: 'মক্কা আল-মুকাররামা', cityEn: 'Makkah', countryBn: 'সৌদি আরব', regionBn: 'মধ্যপ্রাচ্য', lat: 21.4225, lon: 39.8262, utcOffsetHours: 3.0, ianaZone: 'Asia/Riyadh', recommendedMethod: PrayerCalcMethod.ummAlQura),
  WorldPrayerCity(id: 'sa_madinah', cityBn: 'মদিনা আল-মুনাওয়ারা', cityEn: 'Madinah', countryBn: 'সৌদি আরব', regionBn: 'মধ্যপ্রাচ্য', lat: 24.4672, lon: 39.6112, utcOffsetHours: 3.0, ianaZone: 'Asia/Riyadh', recommendedMethod: PrayerCalcMethod.ummAlQura),
  WorldPrayerCity(id: 'sa_riyadh', cityBn: 'রিয়াদ', cityEn: 'Riyadh', countryBn: 'সৌদি আরব', regionBn: 'মধ্যপ্রাচ্য', lat: 24.7136, lon: 46.6753, utcOffsetHours: 3.0, ianaZone: 'Asia/Riyadh', recommendedMethod: PrayerCalcMethod.ummAlQura),
  WorldPrayerCity(id: 'sa_jeddah', cityBn: 'জেদ্দা', cityEn: 'Jeddah', countryBn: 'সৌদি আরব', regionBn: 'মধ্যপ্রাচ্য', lat: 21.4858, lon: 39.1925, utcOffsetHours: 3.0, ianaZone: 'Asia/Riyadh', recommendedMethod: PrayerCalcMethod.ummAlQura),
  WorldPrayerCity(id: 'sa_dammam', cityBn: 'দাম্মাম', cityEn: 'Dammam', countryBn: 'সৌদি আরব', regionBn: 'মধ্যপ্রাচ্য', lat: 26.4207, lon: 50.0888, utcOffsetHours: 3.0, ianaZone: 'Asia/Riyadh', recommendedMethod: PrayerCalcMethod.ummAlQura),
  WorldPrayerCity(id: 'ae_dubai', cityBn: 'দুবাই', cityEn: 'Dubai', countryBn: 'সংযুক্ত আরব আমিরাত', regionBn: 'মধ্যপ্রাচ্য', lat: 25.2048, lon: 55.2708, utcOffsetHours: 4.0, ianaZone: 'Asia/Dubai', recommendedMethod: PrayerCalcMethod.ummAlQura),
  WorldPrayerCity(id: 'ae_abudhabi', cityBn: 'আবুধাবি', cityEn: 'Abu Dhabi', countryBn: 'সংযুক্ত আরব আমিরাত', regionBn: 'মধ্যপ্রাচ্য', lat: 24.4539, lon: 54.3773, utcOffsetHours: 4.0, ianaZone: 'Asia/Dubai', recommendedMethod: PrayerCalcMethod.ummAlQura),
  WorldPrayerCity(id: 'qa_doha', cityBn: 'দোহা', cityEn: 'Doha', countryBn: 'কাতার', regionBn: 'মধ্যপ্রাচ্য', lat: 25.2854, lon: 51.5310, utcOffsetHours: 3.0, ianaZone: 'Asia/Qatar', recommendedMethod: PrayerCalcMethod.ummAlQura),
  WorldPrayerCity(id: 'kw_kuwait', cityBn: 'কুয়েত সিটি', cityEn: 'Kuwait City', countryBn: 'কুয়েত', regionBn: 'মধ্যপ্রাচ্য', lat: 29.3759, lon: 47.9774, utcOffsetHours: 3.0, ianaZone: 'Asia/Kuwait', recommendedMethod: PrayerCalcMethod.ummAlQura),
  WorldPrayerCity(id: 'om_muscat', cityBn: 'মাস্কাট', cityEn: 'Muscat', countryBn: 'ওমান', regionBn: 'মধ্যপ্রাচ্য', lat: 23.5880, lon: 58.3829, utcOffsetHours: 4.0, ianaZone: 'Asia/Muscat', recommendedMethod: PrayerCalcMethod.ummAlQura),
  WorldPrayerCity(id: 'bh_manama', cityBn: 'মানামা', cityEn: 'Manama', countryBn: 'বাহরাইন', regionBn: 'মধ্যপ্রাচ্য', lat: 26.2285, lon: 50.5860, utcOffsetHours: 3.0, ianaZone: 'Asia/Bahrain', recommendedMethod: PrayerCalcMethod.ummAlQura),
  WorldPrayerCity(id: 'ps_jerusalem', cityBn: 'আল-কুদস (জেরুজালেম)', cityEn: 'Jerusalem', countryBn: 'ফিলিস্তিন', regionBn: 'মধ্যপ্রাচ্য', lat: 31.7767, lon: 35.2345, utcOffsetHours: 2.0, ianaZone: 'Asia/Jerusalem', recommendedMethod: PrayerCalcMethod.egypt),
  WorldPrayerCity(id: 'jo_amman', cityBn: 'আম্মান', cityEn: 'Amman', countryBn: 'জর্ডান', regionBn: 'মধ্যপ্রাচ্য', lat: 31.9454, lon: 35.9284, utcOffsetHours: 3.0, ianaZone: 'Asia/Amman', recommendedMethod: PrayerCalcMethod.egypt),
  WorldPrayerCity(id: 'eg_cairo', cityBn: 'কায়রো', cityEn: 'Cairo', countryBn: 'মিশর', regionBn: 'মধ্যপ্রাচ্য', lat: 30.0444, lon: 31.2357, utcOffsetHours: 2.0, ianaZone: 'Africa/Cairo', recommendedMethod: PrayerCalcMethod.egypt),
  WorldPrayerCity(id: 'tr_istanbul', cityBn: 'ইস্তাম্বুল', cityEn: 'Istanbul', countryBn: 'তুরস্ক', regionBn: 'মধ্যপ্রাচ্য', lat: 41.0082, lon: 28.9784, utcOffsetHours: 3.0, ianaZone: 'Europe/Istanbul', recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'tr_ankara', cityBn: 'আঙ্কারা', cityEn: 'Ankara', countryBn: 'তুরস্ক', regionBn: 'মধ্যপ্রাচ্য', lat: 39.9334, lon: 32.8597, utcOffsetHours: 3.0, ianaZone: 'Europe/Istanbul', recommendedMethod: PrayerCalcMethod.mwl),

  // South, Southeast & East Asia
  WorldPrayerCity(id: 'in_kolkata', cityBn: 'কলকাতা', cityEn: 'Kolkata', countryBn: 'ভারত', regionBn: 'এশিয়া', lat: 22.5726, lon: 88.3639, utcOffsetHours: 5.5, ianaZone: 'Asia/Kolkata', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'in_delhi', cityBn: 'নয়াদিল্লি', cityEn: 'New Delhi', countryBn: 'ভারত', regionBn: 'এশিয়া', lat: 28.6139, lon: 77.2090, utcOffsetHours: 5.5, ianaZone: 'Asia/Kolkata', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'in_mumbai', cityBn: 'মুম্বাই', cityEn: 'Mumbai', countryBn: 'ভারত', regionBn: 'এশিয়া', lat: 19.0760, lon: 72.8777, utcOffsetHours: 5.5, ianaZone: 'Asia/Kolkata', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'in_hyderabad', cityBn: 'হায়দরাবাদ', cityEn: 'Hyderabad', countryBn: 'ভারত', regionBn: 'এশিয়া', lat: 17.3850, lon: 78.4867, utcOffsetHours: 5.5, ianaZone: 'Asia/Kolkata', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'pk_karachi', cityBn: 'করাচি', cityEn: 'Karachi', countryBn: 'পাকিস্তান', regionBn: 'এশিয়া', lat: 24.8607, lon: 67.0011, utcOffsetHours: 5.0, ianaZone: 'Asia/Karachi', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'pk_lahore', cityBn: 'লাহোর', cityEn: 'Lahore', countryBn: 'পাকিস্তান', regionBn: 'এশিয়া', lat: 31.5204, lon: 74.3587, utcOffsetHours: 5.0, ianaZone: 'Asia/Karachi', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'pk_islamabad', cityBn: 'ইসলামাবাদ', cityEn: 'Islamabad', countryBn: 'পাকিস্তান', regionBn: 'এশিয়া', lat: 33.6844, lon: 73.0479, utcOffsetHours: 5.0, ianaZone: 'Asia/Karachi', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'lk_colombo', cityBn: 'কলম্বো', cityEn: 'Colombo', countryBn: 'শ্রীলঙ্কা', regionBn: 'এশিয়া', lat: 6.9271, lon: 79.8612, utcOffsetHours: 5.5, ianaZone: 'Asia/Colombo', recommendedMethod: PrayerCalcMethod.karachi),
  WorldPrayerCity(id: 'mv_male', cityBn: 'মালে', cityEn: 'Male', countryBn: 'মালদ্বীপ', regionBn: 'এশিয়া', lat: 4.1755, lon: 73.5093, utcOffsetHours: 5.0, ianaZone: 'Indian/Maldives', recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'my_kl', cityBn: 'কুয়ালালামপুর', cityEn: 'Kuala Lumpur', countryBn: 'মালয়েশিয়া', regionBn: 'এশিয়া', lat: 3.1390, lon: 101.6869, utcOffsetHours: 8.0, ianaZone: 'Asia/Kuala_Lumpur', recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'sg_singapore', cityBn: 'সিঙ্গাপুর', cityEn: 'Singapore', countryBn: 'সিঙ্গাপুর', regionBn: 'এশিয়া', lat: 1.3521, lon: 103.8198, utcOffsetHours: 8.0, ianaZone: 'Asia/Singapore', recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'id_jakarta', cityBn: 'জাকার্তা', cityEn: 'Jakarta', countryBn: 'ইন্দোনেশিয়া', regionBn: 'এশিয়া', lat: -6.2088, lon: 106.8456, utcOffsetHours: 7.0, ianaZone: 'Asia/Jakarta', recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'bn_brunei', cityBn: 'বন্দর সেরি বেগাওয়ান', cityEn: 'Bandar Seri Begawan', countryBn: 'ব্রুনাই', regionBn: 'এশিয়া', lat: 4.9031, lon: 114.9398, utcOffsetHours: 8.0, ianaZone: 'Asia/Brunei', recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'th_bangkok', cityBn: 'ব্যাংকক', cityEn: 'Bangkok', countryBn: 'থাইল্যান্ড', regionBn: 'এশিয়া', lat: 13.7563, lon: 100.5018, utcOffsetHours: 7.0, ianaZone: 'Asia/Bangkok', recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'jp_tokyo', cityBn: 'টোকিও', cityEn: 'Tokyo', countryBn: 'জাপান', regionBn: 'এশিয়া', lat: 35.6762, lon: 139.6503, utcOffsetHours: 9.0, ianaZone: 'Asia/Tokyo', recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'kr_seoul', cityBn: 'সিউল', cityEn: 'Seoul', countryBn: 'দক্ষিণ কোরিয়া', regionBn: 'এশিয়া', lat: 37.5665, lon: 126.9780, utcOffsetHours: 9.0, ianaZone: 'Asia/Seoul', recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'cn_beijing', cityBn: 'বেইজিং', cityEn: 'Beijing', countryBn: 'চীন', regionBn: 'এশিয়া', lat: 39.9042, lon: 116.4074, utcOffsetHours: 8.0, ianaZone: 'Asia/Shanghai', recommendedMethod: PrayerCalcMethod.mwl),

  // Europe
  WorldPrayerCity(id: 'uk_london', cityBn: 'লন্ডন', cityEn: 'London', countryBn: 'যুক্তরাজ্য', regionBn: 'ইউরোপ', lat: 51.5074, lon: -0.1278, utcOffsetHours: 0.0, ianaZone: 'Europe/London', supportsDst: true, recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'uk_birmingham', cityBn: 'বার্মিংহাম', cityEn: 'Birmingham', countryBn: 'যুক্তরাজ্য', regionBn: 'ইউরোপ', lat: 52.4862, lon: -1.8904, utcOffsetHours: 0.0, ianaZone: 'Europe/London', supportsDst: true, recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'uk_manchester', cityBn: 'ম্যানচেস্টার', cityEn: 'Manchester', countryBn: 'যুক্তরাজ্য', regionBn: 'ইউরোপ', lat: 53.4808, lon: -2.2426, utcOffsetHours: 0.0, ianaZone: 'Europe/London', supportsDst: true, recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'fr_paris', cityBn: 'প্যারিস', cityEn: 'Paris', countryBn: 'ফ্রান্স', regionBn: 'ইউরোপ', lat: 48.8566, lon: 2.3522, utcOffsetHours: 1.0, ianaZone: 'Europe/Paris', supportsDst: true, recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'de_berlin', cityBn: 'বার্লিন', cityEn: 'Berlin', countryBn: 'জার্মানি', regionBn: 'ইউরোপ', lat: 52.5200, lon: 13.4050, utcOffsetHours: 1.0, ianaZone: 'Europe/Berlin', supportsDst: true, recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'de_frankfurt', cityBn: 'ফ্রাঙ্কফুর্ট', cityEn: 'Frankfurt', countryBn: 'জার্মানি', regionBn: 'ইউরোপ', lat: 50.1109, lon: 8.6821, utcOffsetHours: 1.0, ianaZone: 'Europe/Berlin', supportsDst: true, recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'it_rome', cityBn: 'রোম', cityEn: 'Rome', countryBn: 'ইতালি', regionBn: 'ইউরোপ', lat: 41.9028, lon: 12.4964, utcOffsetHours: 1.0, ianaZone: 'Europe/Rome', supportsDst: true, recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'es_madrid', cityBn: 'মাদ্রিদ', cityEn: 'Madrid', countryBn: 'স্পেন', regionBn: 'ইউরোপ', lat: 40.4168, lon: -3.7038, utcOffsetHours: 1.0, ianaZone: 'Europe/Madrid', supportsDst: true, recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'nl_amsterdam', cityBn: 'আমস্টারডাম', cityEn: 'Amsterdam', countryBn: 'নেদারল্যান্ডস', regionBn: 'ইউরোপ', lat: 52.3676, lon: 4.9041, utcOffsetHours: 1.0, ianaZone: 'Europe/Amsterdam', supportsDst: true, recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'se_stockholm', cityBn: 'স্টকহোম', cityEn: 'Stockholm', countryBn: 'সুইডেন', regionBn: 'ইউরোপ', lat: 59.3293, lon: 18.0686, utcOffsetHours: 1.0, ianaZone: 'Europe/Stockholm', supportsDst: true, recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'ch_zurich', cityBn: 'জুরিখ', cityEn: 'Zurich', countryBn: 'সুইজারল্যান্ড', regionBn: 'ইউরোপ', lat: 47.3769, lon: 8.5417, utcOffsetHours: 1.0, ianaZone: 'Europe/Zurich', supportsDst: true, recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'ru_moscow', cityBn: 'মস্কো', cityEn: 'Moscow', countryBn: 'রাশিয়া', regionBn: 'ইউরোপ', lat: 55.7558, lon: 37.6173, utcOffsetHours: 3.0, ianaZone: 'Europe/Moscow', recommendedMethod: PrayerCalcMethod.mwl),

  // North America
  WorldPrayerCity(id: 'us_newyork', cityBn: 'নিউ ইয়র্ক', cityEn: 'New York', countryBn: 'যুক্তরাষ্ট্র', regionBn: 'আমেরিকা', lat: 40.7128, lon: -74.0060, utcOffsetHours: -5.0, ianaZone: 'America/New_York', supportsDst: true, recommendedMethod: PrayerCalcMethod.isna),
  WorldPrayerCity(id: 'us_dc', cityBn: 'ওয়াশিংটন ডিসি', cityEn: 'Washington DC', countryBn: 'যুক্তরাষ্ট্র', regionBn: 'আমেরিকা', lat: 38.9072, lon: -77.0369, utcOffsetHours: -5.0, ianaZone: 'America/New_York', supportsDst: true, recommendedMethod: PrayerCalcMethod.isna),
  WorldPrayerCity(id: 'us_chicago', cityBn: 'শিকাগো', cityEn: 'Chicago', countryBn: 'যুক্তরাষ্ট্র', regionBn: 'আমেরিকা', lat: 41.8781, lon: -87.6298, utcOffsetHours: -6.0, ianaZone: 'America/Chicago', supportsDst: true, recommendedMethod: PrayerCalcMethod.isna),
  WorldPrayerCity(id: 'us_houston', cityBn: 'হিউস্টন', cityEn: 'Houston', countryBn: 'যুক্তরাষ্ট্র', regionBn: 'আমেরিকা', lat: 29.7604, lon: -95.3698, utcOffsetHours: -6.0, ianaZone: 'America/Chicago', supportsDst: true, recommendedMethod: PrayerCalcMethod.isna),
  WorldPrayerCity(id: 'us_la', cityBn: 'লস অ্যাঞ্জেলেস', cityEn: 'Los Angeles', countryBn: 'যুক্তরাষ্ট্র', regionBn: 'আমেরিকা', lat: 34.0522, lon: -118.2437, utcOffsetHours: -8.0, ianaZone: 'America/Los_Angeles', supportsDst: true, recommendedMethod: PrayerCalcMethod.isna),
  WorldPrayerCity(id: 'ca_toronto', cityBn: 'টরন্টো', cityEn: 'Toronto', countryBn: 'কানাডা', regionBn: 'আমেরিকা', lat: 43.6532, lon: -79.3832, utcOffsetHours: -5.0, ianaZone: 'America/Toronto', supportsDst: true, recommendedMethod: PrayerCalcMethod.isna),
  WorldPrayerCity(id: 'ca_montreal', cityBn: 'মন্ট্রিল', cityEn: 'Montreal', countryBn: 'কানাডা', regionBn: 'আমেরিকা', lat: 45.5017, lon: -73.5673, utcOffsetHours: -5.0, ianaZone: 'America/Toronto', supportsDst: true, recommendedMethod: PrayerCalcMethod.isna),
  WorldPrayerCity(id: 'ca_vancouver', cityBn: 'ভ্যাঙ্কুভার', cityEn: 'Vancouver', countryBn: 'কানাডা', regionBn: 'আমেরিকা', lat: 49.2827, lon: -123.1207, utcOffsetHours: -8.0, ianaZone: 'America/Vancouver', supportsDst: true, recommendedMethod: PrayerCalcMethod.isna),

  // Oceania & Africa
  WorldPrayerCity(id: 'au_sydney', cityBn: 'সিডনি', cityEn: 'Sydney', countryBn: 'অস্ট্রেলিয়া', regionBn: 'অস্ট্রেলিয়া ও আফ্রিকা', lat: -33.8688, lon: 151.2093, utcOffsetHours: 10.0, ianaZone: 'Australia/Sydney', supportsDst: true, recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'au_melbourne', cityBn: 'মেলবোর্ন', cityEn: 'Melbourne', countryBn: 'অস্ট্রেলিয়া', regionBn: 'অস্ট্রেলিয়া ও আফ্রিকা', lat: -37.8136, lon: 144.9631, utcOffsetHours: 10.0, ianaZone: 'Australia/Melbourne', supportsDst: true, recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'nz_auckland', cityBn: 'অকল্যান্ড', cityEn: 'Auckland', countryBn: 'নিউজিল্যান্ড', regionBn: 'অস্ট্রেলিয়া ও আফ্রিকা', lat: -36.8509, lon: 174.7645, utcOffsetHours: 12.0, ianaZone: 'Pacific/Auckland', supportsDst: true, recommendedMethod: PrayerCalcMethod.mwl),
  WorldPrayerCity(id: 'za_johannesburg', cityBn: 'জোহানেসবার্গ', cityEn: 'Johannesburg', countryBn: 'দক্ষিণ আফ্রিকা', regionBn: 'অস্ট্রেলিয়া ও আফ্রিকা', lat: -26.2041, lon: 28.0473, utcOffsetHours: 2.0, ianaZone: 'Africa/Johannesburg', recommendedMethod: PrayerCalcMethod.egypt),
  WorldPrayerCity(id: 'ng_lagos', cityBn: 'লাগোস', cityEn: 'Lagos', countryBn: 'নাইজেরিয়া', regionBn: 'অস্ট্রেলিয়া ও আফ্রিকা', lat: 6.5244, lon: 3.3792, utcOffsetHours: 1.0, ianaZone: 'Africa/Lagos', recommendedMethod: PrayerCalcMethod.egypt),
  WorldPrayerCity(id: 'ma_casablanca', cityBn: 'কাসাব্লাঙ্কা', cityEn: 'Casablanca', countryBn: 'মরক্কো', regionBn: 'অস্ট্রেলিয়া ও আফ্রিকা', lat: 33.5731, lon: -7.5898, utcOffsetHours: 1.0, ianaZone: 'Africa/Casablanca', recommendedMethod: PrayerCalcMethod.mwl),
];

/// Persistent Global Location, Timezone, Calculation Method, Asr Madhhab & Hijri Adjustment Service
class GlobalPrayerService {
  static final ValueNotifier<int> notifier = ValueNotifier<int>(0);

  static WorldPrayerCity currentCity = kWorldPrayerCities.first; // Dhaka, Bangladesh
  static PrayerCalcMethod method = PrayerCalcMethod.karachi;
  static bool hanafiAsr = true; // true = Hanafi (2x shadow), false = Shafi/Standard (1x shadow)
  static int hijriDayOffset = 0; // -2..+2 moon-sighting adjustment
  static bool dstEnabled = false; // Optional +1h Daylight Saving Time toggle for Europe/US/AU
  static final Map<String, int> prayerOffsets = {
    'sehri': 0,
    'fajr': 0,
    'sunrise': 0,
    'dhuhr': 0,
    'asr': 0,
    'maghrib': 0,
    'isha': 0,
  };

  static int offsetMinutesFor(String key) => prayerOffsets[key] ?? 0;

  static bool get isSouthAsiaCity {
    final c = currentCity.countryBn;
    return c == 'বাংলাদেশ' ||
        c == 'ভারত' ||
        c == 'পাকিস্তান' ||
        c == 'শ্রীলঙ্কা' ||
        c == 'নেপাল' ||
        currentCity.id.startsWith('bd_') ||
        currentCity.id.startsWith('in_') ||
        currentCity.id.startsWith('pk_');
  }

  /// Regional moon-sighting offset for Ramadan countdown (Middle East Feb 8 -> Bangladesh/South Asia Feb 9)
  static int get regionalRamadanDayShift {
    if (hijriDayOffset != 0) return hijriDayOffset;
    return isSouthAsiaCity ? 1 : 0;
  }

  static double get effectiveTzHours => currentCity.utcOffsetHours + ((dstEnabled && currentCity.supportsDst) ? 1.0 : 0.0);

  static PrayerMethodSpec get methodSpec => kPrayerMethodSpecs[method]!;

  /// Returns exact current local wall-clock time in the selected city's timezone
  static DateTime cityNow([DateTime? reference]) {
    final utc = (reference ?? DateTime.now()).toUtc();
    final offsetMins = (effectiveTzHours * 60).round();
    final shifted = utc.add(Duration(minutes: offsetMins));
    return DateTime(
      shifted.year,
      shifted.month,
      shifted.day,
      shifted.hour,
      shifted.minute,
      shifted.second,
    );
  }

  static Future<void> init() async {
    try {
      final p = await QalbeNativeBridge.getPrefs();
      final cityId = p.getString('qalbe_world_city_id') ?? 'bd_dhaka';
      currentCity = kWorldPrayerCities.firstWhere(
        (c) => c.id == cityId,
        orElse: () => kWorldPrayerCities.first,
      );
      final methodIdx = p.getInt('qalbe_prayer_method') ?? currentCity.recommendedMethod.index;
      method = PrayerCalcMethod.values[methodIdx.clamp(0, PrayerCalcMethod.values.length - 1)];
      hanafiAsr = p.getBool('qalbe_asr_hanafi') ?? true;
      hijriDayOffset = (p.getInt('qalbe_hijri_offset') ?? 0).clamp(-2, 2);
      final rawDst = p.getBool('qalbe_dst_enabled') ?? false;
      dstEnabled = currentCity.supportsDst ? rawDst : false;
      if (!currentCity.supportsDst && rawDst) {
        await p.setBool('qalbe_dst_enabled', false);
      }
      final sanitized = p.getBool('qalbe_prayer_offset_v26_sanitized') ?? false;
      bool resetNeeded = false;
      for (final k in prayerOffsets.keys) {
        final v = (p.getInt('qalbe_prayer_offset_$k') ?? 0).clamp(-180, 180);
        prayerOffsets[k] = v;
        if (!sanitized && v.abs() > 30) {
          resetNeeded = true;
        }
      }
      if (!sanitized) {
        if (resetNeeded) {
          for (final k in prayerOffsets.keys) {
            prayerOffsets[k] = 0;
            await p.remove('qalbe_prayer_offset_$k');
          }
        }
        await p.setBool('qalbe_prayer_offset_v26_sanitized', true);
      }
      notifier.value++;
    } catch (_) {}
  }

  static Future<void> selectCity(WorldPrayerCity city, {bool autoMethod = true}) async {
    currentCity = city;
    if (autoMethod) {
      method = city.recommendedMethod;
    }
    if (!city.supportsDst && dstEnabled) {
      dstEnabled = false;
    }
    notifier.value++;
    final p = await QalbeNativeBridge.getPrefs();
    await p.setString('qalbe_world_city_id', city.id);
    if (!city.supportsDst) {
      await p.setBool('qalbe_dst_enabled', false);
    }
    if (autoMethod) {
      await p.setInt('qalbe_prayer_method', method.index);
    }
  }

  static Future<void> setMethod(PrayerCalcMethod m) async {
    method = m;
    notifier.value++;
    final p = await QalbeNativeBridge.getPrefs();
    await p.setInt('qalbe_prayer_method', m.index);
  }

  static Future<void> setHanafiAsr(bool hanafi) async {
    hanafiAsr = hanafi;
    notifier.value++;
    final p = await QalbeNativeBridge.getPrefs();
    await p.setBool('qalbe_asr_hanafi', hanafi);
  }

  static Future<void> setHijriOffset(int days) async {
    hijriDayOffset = days.clamp(-2, 2);
    notifier.value++;
    final p = await QalbeNativeBridge.getPrefs();
    await p.setInt('qalbe_hijri_offset', hijriDayOffset);
  }

  static Future<void> setPrayerOffset(String key, int minutes) async {
    final clamped = minutes.clamp(-180, 180);
    prayerOffsets[key] = clamped;
    notifier.value++;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setInt('qalbe_prayer_offset_$key', clamped);
    } catch (_) {}
  }

  static Future<void> resetPrayerOffsets() async {
    for (final k in prayerOffsets.keys) {
      prayerOffsets[k] = 0;
    }
    notifier.value++;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      for (final k in prayerOffsets.keys) {
        await p.remove('qalbe_prayer_offset_$k');
      }
    } catch (_) {}
  }

  static Future<void> setDst(bool enabled) async {
    final effective = currentCity.supportsDst ? enabled : false;
    dstEnabled = effective;
    notifier.value++;
    final p = await QalbeNativeBridge.getPrefs();
    await p.setBool('qalbe_dst_enabled', effective);
  }

  /// Localized label for calculation method (prevents Bengali leakage in non-Bengali languages).
  static String localizedMethodName(PrayerCalcMethod m) {
    if (QalbeLocaleService.isBengali) {
      return kPrayerMethodSpecs[m]?.nameBn ?? '';
    }
    switch (m) {
      case PrayerCalcMethod.karachi:
        return 'University of Islamic Sciences, Karachi (18° / 18°)';
      case PrayerCalcMethod.mwl:
        return 'Muslim World League — MWL (18° / 17°)';
      case PrayerCalcMethod.ummAlQura:
        return 'Umm al-Qura University, Makkah (18.5° / 90m)';
      case PrayerCalcMethod.isna:
        return 'ISNA — North America (15° / 15°)';
      case PrayerCalcMethod.egypt:
        return 'Egyptian General Authority of Survey (19.5° / 17.5°)';
    }
  }

  static String localizedMethodShort(PrayerCalcMethod m) {
    if (QalbeLocaleService.isBengali) {
      return kPrayerMethodSpecs[m]?.shortBn ?? '';
    }
    switch (m) {
      case PrayerCalcMethod.karachi:
        return 'Karachi (18°/18°)';
      case PrayerCalcMethod.mwl:
        return 'MWL (18°/17°)';
      case PrayerCalcMethod.ummAlQura:
        return 'Umm al-Qura';
      case PrayerCalcMethod.isna:
        return 'ISNA (15°/15°)';
      case PrayerCalcMethod.egypt:
        return 'Egypt (19.5°/17.5°)';
    }
  }

  /// Pure Haversine nearest-city finder from GPS/network coordinates.
  static WorldPrayerCity nearestCityForCoordinates(double lat, double lon) {
    WorldPrayerCity best = kWorldPrayerCities.first;
    double bestDist = double.infinity;
    const double r = 6371.0;
    for (final c in kWorldPrayerCities) {
      final dLat = (c.lat - lat) * math.pi / 180.0;
      final dLon = (c.lon - lon) * math.pi / 180.0;
      final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
          math.cos(lat * math.pi / 180.0) *
              math.cos(c.lat * math.pi / 180.0) *
              math.sin(dLon / 2) *
              math.sin(dLon / 2);
      final dist = 2 * r * math.atan2(math.sqrt(a), math.sqrt((1 - a).clamp(0.0, 1.0)));
      if (dist < bestDist) {
        bestDist = dist;
        best = c;
      }
    }
    return best;
  }

  /// Zero-permission fallback: matches device's current UTC offset to the best city.
  static WorldPrayerCity detectCityByDeviceTimezone([DateTime? now]) {
    final offsetHours = (now ?? DateTime.now()).timeZoneOffset.inMinutes / 60.0;
    WorldPrayerCity best = kWorldPrayerCities.first;
    double bestDiff = double.infinity;
    for (final c in kWorldPrayerCities) {
      final diff = (c.utcOffsetHours - offsetHours).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        best = c;
      }
    }
    return best;
  }

  static Future<WorldPrayerCity> selectNearestByCoordinates(double lat, double lon) async {
    final city = nearestCityForCoordinates(lat, lon);
    await selectCity(city, autoMethod: true);
    return city;
  }
}
