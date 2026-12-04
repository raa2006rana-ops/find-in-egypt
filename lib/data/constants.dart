import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

const categories = ['Bags', 'Electronics', 'Wallets', 'Documents', 'Keys', 'Jewelry', 'Clothes', 'Pets', 'Other'];

IconData categoryIcon(String c) {
  switch (c) {
    case 'Bags': return Icons.backpack_outlined;
    case 'Electronics': return Icons.smartphone;
    case 'Wallets': return Icons.account_balance_wallet_outlined;
    case 'Documents': return Icons.badge_outlined;
    case 'Keys': return Icons.vpn_key_outlined;
    case 'Jewelry': return Icons.diamond_outlined;
    case 'Clothes': return Icons.checkroom;
    case 'Pets': return Icons.pets;
    default: return Icons.inventory_2_outlined;
  }
}

const governorates = [
  'Cairo', 'Giza', 'Alexandria', 'Qalyubia', 'Dakahlia', 'Sharqia', 'Gharbia', 'Monufia',
  'Beheira', 'Port Said', 'Suez', 'Ismailia', 'Fayoum', 'Beni Suef', 'Minya', 'Assiut',
  'Sohag', 'Qena', 'Luxor', 'Aswan', 'Red Sea', 'South Sinai', 'North Sinai', 'Matrouh',
];

/// المحافظات الأشهر: اللي متاحة في Help Me Find It (طلب بحث + تغطية الفرق)
const popularGovernorates = [
  'Cairo', 'Giza', 'Alexandria', 'Qalyubia', 'Luxor', 'Aswan', 'Red Sea', 'South Sinai', 'Port Said', 'Dakahlia',
];

/// مركز أمانات (بيانات تجريبية للعرض: الإحداثيات تقريبية والعناوين والأرقام لازم تتراجع قبل الاستخدام الحقيقي)
class AmanatCenter {
  final String name, address, phone, hours;
  final LatLng pos;
  const AmanatCenter(this.name, this.address, this.phone, this.hours, this.pos);
}

const amanatCenters = [
  AmanatCenter('Cairo Amanat Center', 'Ramses St., Cairo', '+20 2 2395 6678', 'Sun - Thu, 8:00 AM - 4:00 PM', LatLng(30.0626, 31.2497)),
  AmanatCenter('Giza Amanat Center', 'Giza Square, Giza', '+20 2 3570 0000', 'Sun - Thu, 8:00 AM - 4:00 PM', LatLng(30.0131, 31.2089)),
  AmanatCenter('Alexandria Amanat Center', 'Raml Station, Alexandria', '+20 3 486 0000', 'Sun - Thu, 8:00 AM - 3:00 PM', LatLng(31.2001, 29.9187)),
  AmanatCenter('Nasr City Amanat Center', 'Abbas El Akkad St., Nasr City', '+20 2 2260 0000', 'Sun - Thu, 9:00 AM - 3:00 PM', LatLng(30.0561, 31.3301)),
  AmanatCenter('Maadi Amanat Center', 'Road 9, Maadi, Cairo', '+20 2 2358 0000', 'Sun - Thu, 9:00 AM - 3:00 PM', LatLng(29.9602, 31.2569)),
];

/// مدن ومناطق رئيسية لكل محافظة (قائمة مختارة، مش كل مناطق مصر).
/// لو المكان مش موجود المستخدم يختار "Other" ويكتبه بنفسه.
const otherPlace = 'Other (type manually)';

const citiesByGovernorate = <String, List<String>>{
  'Cairo': ['Nasr City', 'Heliopolis', 'Maadi', 'Downtown', 'Zamalek', 'New Cairo', 'Shubra', 'Helwan', 'Ain Shams', 'El Marg', 'Mokattam', 'Abbasia', 'El Shorouk', 'Obour City', 'Badr City', 'Dar El Salam', 'El Basatin', 'Madinaty', 'El Rehab', '15th of May City', 'El Matareya', 'El Zeitoun', 'Hadayek El Kobba', 'El Salam City'],
  'Giza': ['Dokki', 'Mohandessin', 'Agouza', 'Haram', 'Faisal', '6th of October City', 'Sheikh Zayed', 'Imbaba', 'Boulaq El Dakrour', 'Warraq', 'Omraniya', 'Hawamdeya', 'Badrashin', 'El Saf', 'Atfih', 'Ayat', 'Kerdasa'],
  'Alexandria': ['Montaza', 'El Raml', 'Sidi Gaber', 'Smouha', 'Miami', 'Stanley', 'Agami', 'Borg El Arab', 'Glim', 'Bahary', 'El Mansheya', 'Karmouz', 'Moharram Bey', 'El Amreya', 'El Asafra', 'El Mandara', 'Sidi Bishr', 'Laurent'],
  'Qalyubia': ['Banha', 'Shubra El Kheima', 'Qalyub', 'El Khanka', 'El Khosous', 'Shibin El Qanater', 'Tukh', 'Kafr Shukr', 'El Qanater El Khayriyya'],
  'Dakahlia': ['Mansoura', 'Talkha', 'Mit Ghamr', 'Dekernes', 'Aga', 'Sherbin', 'Belqas', 'El Manzala', 'Sinbillawin', 'Mit Salsil', 'Gamasa', 'Bani Ubaid'],
  'Sharqia': ['Zagazig', '10th of Ramadan City', 'Belbeis', 'Abu Hammad', 'Minya El Qamh', 'Faqous', 'Hihya', 'Abu Kebir', 'Mashtoul El Souk', 'Diyarb Negm', 'Kafr Saqr'],
  'Gharbia': ['Tanta', 'El Mahalla El Kubra', 'Kafr El Zayat', 'Zefta', 'Samannoud', 'Basyoun', 'Qutour', 'Santa'],
  'Monufia': ['Shebin El Kom', 'Menouf', 'Sadat City', 'Ashmoun', 'Quesna', 'Tala', 'Berket El Sab', 'Bagour', 'El Shohada'],
  'Beheira': ['Damanhour', 'Kafr El Dawwar', 'Rashid', 'Edko', 'Abu Hummus', 'Kom Hamada', 'Hosh Isa', 'Itay El Barud', 'Wadi El Natrun', 'El Mahmoudiyah', 'Delengat', 'Abu El Matamir'],
  'Port Said': ['Port Fouad', 'El Arab', 'El Zohour', 'El Manakh', 'El Dawahi', 'El Sharq', 'El Ganoub'],
  'Suez': ['Suez City', 'Arbaeen', 'Ganayen', 'Faisal', 'Ataka'],
  'Ismailia': ['Ismailia City', 'Fayed', 'Qantara East', 'Qantara West', 'Tell El Kebir', 'Abu Suwir', 'Qassasin'],
  'Fayoum': ['Fayoum City', 'Ibsheway', 'Tamiya', 'Sinnuris', 'Itsa', 'Yusuf El Seddik'],
  'Beni Suef': ['Beni Suef City', 'El Wasta', 'Nasser', 'Ihnasya', 'Beba', 'Fashn', 'Samasta', 'New Beni Suef'],
  'Minya': ['Minya City', 'Mallawi', 'Samalut', 'Maghagha', 'Beni Mazar', 'Matai', 'Abu Qirqas', 'Deir Mawas', 'Adwa'],
  'Assiut': ['Assiut City', 'Dairut', 'Manfalut', 'Abnub', 'Abu Tig', 'Sidfa', 'El Qusiya', 'El Ghanayem', 'Sahel Selim'],
  'Sohag': ['Sohag City', 'Akhmim', 'Girga', 'Tahta', 'El Maragha', 'Juhayna', 'Tima', 'El Balyana', 'Dar El Salam'],
  'Qena': ['Qena City', 'Nag Hammadi', 'Qus', 'Dishna', 'Abu Tesht', 'Farshut', 'Naqada'],
  'Luxor': ['Luxor City', 'Karnak', 'Esna', 'Armant', 'Tod', 'El Qurna', 'El Bayadiya', 'El Zinia'],
  'Aswan': ['Aswan City', 'Edfu', 'Kom Ombo', 'Nasr El Nuba', 'Daraw', 'Abu Simbel', 'Kalabsha'],
  'Red Sea': ['Hurghada', 'Safaga', 'Quseir', 'Marsa Alam', 'El Gouna', 'Ras Gharib', 'Shalateen', 'Halayeb'],
  'South Sinai': ['Sharm El Sheikh', 'Dahab', 'Nuweiba', 'Taba', 'Saint Catherine', 'Ras Sudr', 'El Tor', 'Abu Zenima', 'Abu Rudeis'],
  'North Sinai': ['Arish', 'Sheikh Zuweid', 'Rafah', 'Bir al-Abd', 'Nakhl', 'Hasna'],
  'Matrouh': ['Marsa Matrouh', 'Siwa', 'El Alamein', 'El Dabaa', 'Sidi Barrani', 'Salloum', 'Hammam', 'Alam El Roum', 'North Coast'],
};
