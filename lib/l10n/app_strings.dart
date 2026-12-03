// GENERATED from i18n/strings.py — English / Sinhala (සිංහල) / Tamil (தமிழ்).
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class AppStrings {
  AppStrings(this.locale);
  final Locale locale;

  static const supported = [Locale('en'), Locale('si'), Locale('ta')];
  static const delegate = _AppStringsDelegate();

  static AppStrings of(BuildContext context) =>
      Localizations.of<AppStrings>(context, AppStrings) ?? AppStrings(const Locale('en'));

  int get _i => locale.languageCode == 'si' ? 1 : (locale.languageCode == 'ta' ? 2 : 0);
  bool get isEn => _i == 0;
  String _p(String en, String si, String ta) => _i == 1 ? si : (_i == 2 ? ta : en);

  /// Looks up type_*, group_*, listing_*, unit_*, status_*, sort_*, district_* labels.
  String dyn(String key) {
    final v = _dyn[key];
    return v == null ? key : v[_i];
  }

  String get appTagline => _p("All your property listings, photos and owner contacts — safely in your pocket.", "ඔබේ දේපළ ලැයිස්තු, ෆොටෝ සහ අයිතිකරුවන්ගේ අංක — සියල්ලම ආරක්ෂිතව ඔබේ සාක්කුවේ.", "உங்கள் சொத்து விவரங்கள், போட்டோக்கள், உரிமையாளர் எண்கள் — எல்லாமே பாதுகாப்பாக உங்கள் கையிலேயே.");
  String get featPhotos => _p("Photos, videos & prices", "ෆොටෝ, වීඩියෝ සහ මිල ගණන්", "போட்டோ, வீடியோ & விலை");
  String get featSearch => _p("Find any listing in seconds", "ඕනෑම දේපළක් තත්පර කිහිපයකින් හොයාගන්න", "எந்த சொத்தையும் சில நொடிகளில் கண்டுபிடிக்கலாம்");
  String get featOffline => _p("Works offline", "Works offline", "Works offline");
  String get continueGoogle => _p("Continue with Google", "Google සමග ඉදිරියට යන්න", "Google மூலம் தொடரவும்");
  String get terms => _p("By continuing you agree to our Terms & Privacy Policy", "ඉදිරියට යාමෙන් ඔබ අපගේ නියම සහ රහස්‍යතා ප්‍රතිපත්තියට එකඟ වේ", "தொடர்வதன் மூலம் எங்கள் விதிமுறைகள் & தனியுரிமைக் கொள்கையை ஏற்கிறீர்கள்");
  String get signInFailed => _p("Sign-in failed. Check your internet connection and try again.", "ලොග් වෙන්න බැරි වුණා. අන්තර්ජාල සම්බන්ධතාව බලලා නැවත උත්සාහ කරන්න.", "உள்நுழைய முடியவில்லை. இணைய இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.");
  String get chooseLanguage => _p("Choose your language", "ඔබේ භාෂාව තෝරන්න", "உங்கள் மொழியைத் தேர்ந்தெடுங்கள்");
  String get language => _p("Language", "භාෂාව", "மொழி");
  String get navListings => _p("Listings", "ලැයිස්තුව", "பட்டியல்");
  String get navFavorites => _p("Favorites", "ප්‍රියතම", "பிடித்தவை");
  String get navProfile => _p("Profile", "Profile", "Profile");
  String get addProperty => _p("Add property", "දේපළක් එක් කරන්න", "சொத்தைச் சேர்க்க");
  String get searchHint => _p("Search title, city, owner, phone…", "Title, නගරය, අයිතිකරු, දුරකථන අංකය හොයන්න…", "Title, ஊர், உரிமையாளர், போன்…");
  String get all => _p("All", "සියල්ල", "அனைத்தும்");
  String get errorTitle => _p("Something went wrong", "මොකක්හරි වැරැද්දක් වුණා", "ஏதோ தவறு நடந்துவிட்டது");
  String get errorLoad => _p("Could not load listings.", "ලැයිස්තුව ලෝඩ් කරන්න බැරි වුණා.", "பட்டியலை ஏற்ற முடியவில்லை.");
  String get tryAgain => _p("Try again", "නැවත උත්සාහ කරන්න", "மீண்டும் முயற்சி");
  String get noFavTitle => _p("No favorites yet", "තාම ප්‍රියතම කිසිවක් නැහැ", "பிடித்தவை எதுவும் இன்னும் இல்லை");
  String get noFavMsg => _p("Tap the heart on a listing to keep it here.", "ලැයිස්තුවක ❤️ ඔබලා මෙතන තියාගන්න.", "பட்டியலில் ❤️ ஐ அழுத்தினால் இங்கே சேமிக்கப்படும்.");
  String get noMatchTitle => _p("No matching properties", "ගැළපෙන දේපළ කිසිවක් නැහැ", "பொருத்தமான சொத்துகள் எதுவும் இல்லை");
  String get noMatchMsg => _p("Try a different search or clear the filters.", "වෙන වචනයකින් හොයන්න, නැත්නම් ෆිල්ටර් අයින් කරන්න.", "வேறு தேடலை முயற்சிக்கவும் அல்லது வடிகட்டிகளை நீக்கவும்.");
  String get noPropsTitle => _p("No properties yet", "තාම දේපළ කිසිවක් නැහැ", "இன்னும் சொத்துகள் எதுவும் இல்லை");
  String get noPropsMsg => _p("Tap \"Add property\" to save your first listing.", "\"දේපළක් එක් කරන්න\" ඔබලා ඔබේ පළමු දේපළ සේව් කරන්න.", "\"சொத்தைச் சேர்க்க\" என்பதைத் தட்டி உங்கள் முதல் பட்டியலைச் சேமிக்கவும்.");
  String get filterSort => _p("Filter & sort", "ෆිල්ටර් සහ පෙළගැස්වීම", "வடிகட்டு & வரிசை");
  String get reset => _p("Reset", "Reset", "Reset");
  String get sortBy => _p("Sort by", "පෙළගස්වන්න", "வரிசைப்படுத்து");
  String get listingTypeL => _p("Listing type", "දැන්වීම් වර්ගය", "பட்டியல் வகை");
  String get propertyTypeL => _p("Property type", "දේපළ වර්ගය", "சொத்து வகை");
  String get statusL => _p("Status", "තත්ත්වය", "நிலை");
  String get district => _p("District", "දිස්ත්‍රික්කය", "மாவட்டம்");
  String get anyDistrict => _p("Any district", "ඕනෑම දිස්ත්‍රික්කයක්", "எந்த மாவட்டமும்");
  String get priceRs => _p("Price (Rs.)", "මිල (රු.)", "விலை (ரூ.)");
  String get min => _p("Min", "අවම", "குறைந்தபட்சம்");
  String get max => _p("Max", "උපරිම", "அதிகபட்சம்");
  String get bedrooms => _p("Bedrooms", "නිදන කාමර", "படுக்கையறைகள்");
  String get bathrooms => _p("Bathrooms", "නාන කාමර", "குளியலறைகள்");
  String get showResults => _p("Show results", "ප්‍රතිඵල පෙන්වන්න", "முடிவுகளைக் காட்டு");
  String bedShort(int n) => _p("$n bed", "නිදන කාමර $n", "$n படுக்கை");
  String bathShort(int n) => _p("$n bath", "නාන කාමර $n", "$n குளியலறை");
  String sqftValue(String size) => _p("$size sqft", "වර්ග අඩි $size", "$size சதுர அடி");
  String get rs => _p("Rs.", "රු.", "ரூ.");
  String get priceOnRequest => _p("Price on request", "Price on request", "Price on request");
  String get lakh => _p("", "ලක්ෂ", "லட்சம்");
  String get crore => _p("", "කෝටි", "கோடி");
  String get deleteTitle => _p("Delete property?", "දේපළ මකන්නද?", "சொத்தை நீக்கவா?");
  String deleteMsg(String title) => _p("\"$title\" and all its photos and videos will be permanently removed from this device.", "\"$title\" සහ එහි ෆොටෝ, වීඩියෝ සියල්ලම මේ ෆෝන් එකෙන් සදහටම මැකෙනවා.", "\"$title\" மற்றும் அதன் அனைத்து போட்டோ, வீடியோக்களும் இந்த போனிலிருந்து நிரந்தரமாக நீக்கப்படும்.");
  String get propertyDeleted => _p("Property deleted", "දේපළ මැකුවා", "சொத்து நீக்கப்பட்டது");
  String get notFoundTitle => _p("Property not found", "දේපළ හොයාගන්න බැහැ", "சொத்து கிடைக்கவில்லை");
  String get notFoundMsg => _p("It may have been deleted.", "ඒක මැකිලා ඇති.", "அது நீக்கப்பட்டிருக்கலாம்.");
  String get edit => _p("Edit", "සංස්කරණය", "திருத்து");
  String get delete => _p("Delete", "මකන්න", "நீக்கு");
  String get cancel => _p("Cancel", "අවලංගු කරන්න", "ரத்து செய்");
  String markAs(String status) => _p("Mark as $status", "$status ලෙස සලකුණු කරන්න", "$status என குறிக்கவும்");
  String get typeL => _p("Type", "වර්ගය", "வகை");
  String get landSize => _p("Land size", "ඉඩමේ ප්‍රමාණය", "நில அளவு");
  String get floorArea => _p("Floor area", "බිම් ප්‍රමාණය", "கட்டட பரப்பளவு");
  String get added => _p("Added", "එක් කළ දිනය", "சேர்த்த தேதி");
  String get price => _p("Price", "මිල", "விலை");
  String get keyDetails => _p("Key details", "ප්‍රධාන විස්තර", "முக்கிய விவரங்கள்");
  String get description => _p("Description", "විස්තරය", "விவரம்");
  String get location => _p("Location", "ස්ථානය", "இடம்");
  String get locationNotSet => _p("Location not set", "ස්ථානය දාලා නැහැ", "இடம் குறிப்பிடவில்லை");
  String get locationPinned => _p("Pinned on map", "සිතියමේ පින් කරලා ඇත", "வரைபடத்தில் குறிக்கப்பட்டது");
  String get openMap => _p("Open map", "සිතියම බලන්න", "வரைபடம் திற");
  String get directions => _p("Directions", "මාර්ගය", "வழி");
  String get searchMaps => _p("Search in Google Maps", "Google Maps එකේ හොයන්න", "Google Maps-இல் தேடு");
  String get owner => _p("Owner", "අයිතිකරු", "உரிமையாளர்");
  String get notSet => _p("Not set", "ඇතුළත් කර නැහැ", "குறிப்பிடவில்லை");
  String get sms => _p("SMS", "SMS", "SMS");
  String get call => _p("Call", "අමතන්න", "அழை");
  String get whatsapp => _p("WhatsApp", "WhatsApp", "WhatsApp");
  String get callOwner => _p("Call owner", "අයිතිකරුට අමතන්න", "உரிமையாளரை அழை");
  String whatsappMsg(String title) => _p("Hi, regarding your property: $title", "ආයුබෝවන්, ඔබේ දේපළ ගැන: $title", "வணக்கம், உங்கள் சொத்து பற்றி: $title");
  String get profile => _p("Profile", "Profile", "Profile");
  String get properties => _p("Properties", "දේපළ", "சொத்துகள்");
  String get mediaStorage => _p("Media storage", "Media storage", "Media storage");
  String get cloudBackup => _p("Cloud Backup", "Cloud Backup", "Cloud Backup");
  String get comingSoon => _p("COMING SOON", "COMING SOON", "COMING SOON");
  String get cloudMsg => _p("Your data is stored only on this phone for now. Premium cloud backup will keep it safe if your phone is lost.", "දැනට ඔබේ දත්ත තියෙන්නේ මේ ෆෝන් එකේ විතරයි. ෆෝන් එක නැති වුණොත් ආරක්ෂා කරගන්න ප්‍රීමියම් ක්ලවුඩ් බැකප් එක උදව් වෙනවා.", "இப்போதைக்கு உங்கள் தரவு இந்த போனில் மட்டுமே சேமிக்கப்படுகிறது. போன் தொலைந்தால் பாதுகாக்க பிரீமியம் கிளவுட் பேக்கப் உதவும்.");
  String get about => _p("About", "About", "About");
  String get signOut => _p("Sign out", "Sign out", "Sign out");
  String get signOutTitle => _p("Sign out?", "Sign out?", "Sign out?");
  String get signOutMsg => _p("Your listings stay saved on this device and will be here when you sign in again with the same Google account.", "ඔබේ දේපළ මේ ෆෝන් එකේ සේව් වෙලා තියෙනවා. ඒ Google ගිණුමෙන්ම ආයෙත් ලොග් වුණාම ඒවා ලැබෙනවා.", "உங்கள் பட்டியல்கள் இந்த போனில் சேமிக்கப்பட்டிருக்கும். அதே Google கணக்கில் மீண்டும் உள்நுழைந்தால் அவை இங்கே இருக்கும்.");
  String get broker => _p("Broker", "බ්‍රෝකර්", "புரோக்கர்");
  String get video => _p("Video", "වීඩියෝ", "வீடியோ");
  String get cannotPlay => _p("Could not play this video", "Could not play this video", "Could not play this video");
  String get tapToPlay => _p("Tap to play", "ප්ලේ කරන්න ඔබන්න", "இயக்கத் தட்டவும்");
  String get editProperty => _p("Edit property", "Edit property", "Edit property");
  String get saveChanges => _p("Save changes", "Save changes", "Save changes");
  String get saveProperty => _p("Save property", "Save property", "Save property");
  String get propertyUpdated => _p("Property updated", "Property updated", "Property updated");
  String get propertySaved => _p("Property saved", "දේපළ සේව් වුණා", "சொத்து சேமிக்கப்பட்டது");
  String couldNotSave(String e) => _p("Could not save: $e", "සේව් කරන්න බැරි වුණා: $e", "சேமிக்க முடியவில்லை: $e");
  String get fixFields => _p("Please fix the highlighted fields", "රතු පාටින් පෙන්වපු තැන් නිවැරදි කරන්න", "குறிக்கப்பட்ட புலங்களைச் சரிசெய்யவும்");
  String get discardTitle => _p("Discard changes?", "Discard changes?", "Discard changes?");
  String get discardMsg => _p("Your unsaved changes will be lost.", "සේව් නොකළ වෙනස්කම් නැති වෙයි.", "சேமிக்காத மாற்றங்கள் இழக்கப்படும்.");
  String get discard => _p("Discard", "අත්හරින්න", "விடு");
  String get secPhotos => _p("Photos & videos", "ෆොටෝ සහ වීඩියෝ", "போட்டோ & வீடியோ");
  String get secBasic => _p("Basic info", "මූලික තොරතුරු", "அடிப்படை விவரங்கள்");
  String get secPrice => _p("Price & size", "මිල සහ ප්‍රමාණය", "விலை & அளவு");
  String get descHint => _p("Road access, water, electricity, nearby town, deeds…", "පාර, වතුර, ලයිට්, ළඟම නගරය, ඔප්පු…", "சாலை வசதி, தண்ணீர், மின்சாரம், அருகிலுள்ள நகரம், உறுதி/பத்திரம்…");
  String get pickGallery => _p("Photos from gallery", "ගැලරියෙන් ෆොටෝ", "கேலரியிலிருந்து போட்டோ");
  String get takePhoto => _p("Take a photo", "ෆොටෝ එකක් ගන්න", "போட்டோ எடு");
  String get videoGallery => _p("Video from gallery", "ගැලරියෙන් වීඩියෝ", "கேலரியிலிருந்து வீடியோ");
  String get recordVideo => _p("Record a video", "වීඩියෝ එකක් ගන්න", "வீடியோ பதிவு செய்");
  String get setCover => _p("Set as cover photo", "ප්‍රධාන ෆොටෝව කරන්න", "முகப்புப் படமாக அமை");
  String get view => _p("View", "බලන්න", "பார்");
  String get moveLeft => _p("Move left", "වමට ගෙනයන්න", "இடப்பக்கம் நகர்த்து");
  String get moveRight => _p("Move right", "දකුණට ගෙනයන්න", "வலப்பக்கம் நகர்த்து");
  String get remove => _p("Remove", "ඉවත් කරන්න", "நீக்கு");
  String maxVideos(int n) => _p("Maximum $n videos per property", "එක දේපළකට වීඩියෝ උපරිම $nයි", "ஒரு சொத்துக்கு அதிகபட்சம் $n வீடியோக்கள்");
  String maxPhotos(int n) => _p("Maximum $n photos per property", "එක දේපළකට ෆොටෝ උපරිම $nයි", "ஒரு சொத்துக்கு அதிகபட்சம் $n போட்டோக்கள்");
  String onlyMore(int n) => _p("Only $n more photos allowed — extra ones skipped", "තව ෆොටෝ $nක් විතරයි දාන්න පුළුවන් — අමතර ඒවා අතහැරියා", "இன்னும் $n போட்டோக்கள் மட்டுமே சேர்க்கலாம் — மீதமுள்ளவை தவிர்க்கப்பட்டன");
  String couldNotOpenVideo(String e) => _p("Could not open video: $e", "වීඩියෝව විවෘත කරන්න බැරි වුණා: $e", "வீடியோவைத் திறக்க முடியவில்லை: $e");
  String couldNotOpenCamera(String e) => _p("Could not open camera/gallery: $e", "කැමරාව/ගැලරිය විවෘත කරන්න බැරි වුණා: $e", "கேமரா/கேலரியைத் திறக்க முடியவில்லை: $e");
  String get add => _p("Add", "එක් කරන්න", "சேர்");
  String get cover => _p("COVER", "COVER", "COVER");
  String mediaSummary(int i, int mi, int mv, int v) => _p("$i/$mi photos · $v/$mv videos · tap an item for options", "ෆොටෝ $i/$mi · වීඩියෝ $v/$mv · විකල්ප සඳහා ඔබන්න", "போட்டோ $i/$mi · வீடியோ $v/$mv · விருப்பங்களுக்குத் தட்டவும்");
  String get titleLabel => _p("Title *", "මාතෘකාව *", "தலைப்பு *");
  String get titleHint => _p("e.g. 20P bare land in Slave Island", "උදා: කොම්පඤ්ඤ වීදියෙන් පර්චස් 20ක හිස් ඉඩමක්", "எ.கா: கொம்பனித் தெருவில் 20 பேர்ச் வெற்று நிலம்");
  String get titleError => _p("Enter a title (min 3 characters)", "මාතෘකාවක් දාන්න (අකුරු 3ක් හෝ වැඩි)", "தலைப்பை உள்ளிடவும் (குறைந்தது 3 எழுத்துகள்)");
  String get propertyTypeStar => _p("Property type *", "දේපළ වර්ගය *", "சொத்து வகை *");
  String get unit => _p("Unit", "ඒකකය", "அலகு");
  String get invalidNumber => _p("Invalid number", "වැරදි අංකයක්", "தவறான எண்");
  String get floorAreaSqft => _p("Floor area (sqft)", "බිම් ප්‍රමාණය (වර්ග අඩි)", "கட்டட பரப்பளவு (சதுர அடி)");
  String get cityTown => _p("City / town", "නගරය / ටවුම", "ஊர் / நகரம்");
  String get cityHint => _p("e.g. Kurunegala", "උදා: කුරුණෑගල", "எ.கா: கிளிநொச்சி");
  String get address => _p("Address / directions", "ලිපිනය / පාර විස්තරය", "முகவரி / வழி விவரம்");
  String get mapLocation => _p("Map location", "සිතියමේ ස්ථානය", "வரைபடத்தில் இடம்");
  String get noPin => _p("No pin yet. Add one so you can open the exact spot later.", "තාම පින් එකක් නැහැ. පස්සේ හරියටම ඒ තැන බලන්න එකක් දාන්න.", "இன்னும் பின் இல்லை. பின்னர் சரியான இடத்தைத் திறக்க ஒன்றைச் சேர்க்கவும்.");
  String get myLocation => _p("My location", "මගේ ස්ථානය", "என் இடம்");
  String get adjustPin => _p("Adjust pin", "පින් එක හදන්න", "பின்னைச் சரிசெய்");
  String get pickOnMap => _p("Pick on map", "සිතියමෙන් තෝරන්න", "வரைபடத்தில் தேர்வு");
  String get removePin => _p("Remove pin", "පින් එක අයින් කරන්න", "பின்னை நீக்கு");
  String get ownerName => _p("Owner name", "අයිතිකරුගේ නම", "உரிமையாளர் பெயர்");
  String get ownerPhoneStar => _p("Owner phone *", "අයිතිකරුගේ දුරකථන අංකය *", "உரிமையாளர் போன் *");
  String get ownerPhoneHint => _p("07X XXX XXXX", "07X XXX XXXX", "07X XXX XXXX");
  String get secondPhone => _p("Second phone (optional)", "දෙවන අංකය (අනිවාර්ය නැහැ)", "இரண்டாவது போன் (விருப்பம்)");
  String get phoneRequired => _p("Enter the owner phone number", "අයිතිකරුගේ දුරකථන අංකය දාන්න", "உரிமையாளர் போன் எண்ணை உள்ளிடவும்");
  String get phoneInvalid => _p("Enter a valid phone number", "නිවැරදි දුරකථන අංකයක් දාන්න", "சரியான போன் எண்ணை உள்ளிடவும்");
  String locationSaved(int m) => _p("Location saved (accuracy about $m m)", "ස්ථානය සේව් වුණා (නිරවද්‍යතාව මීටර් $mක් පමණ)", "இடம் சேமிக்கப்பட்டது (துல்லியம் சுமார் $m மீ)");
  String get pickLocation => _p("Pick location", "ස්ථානය තෝරන්න", "இடத்தைத் தேர்வு செய்");
  String get dragMap => _p("Drag the map to place the pin on the property", "සිතියම අදිමින් පින් එක දේපළ තියෙන තැනට ගෙනෙන්න", "வரைபடத்தை இழுத்து பின்னை சொத்தின் மேல் வையுங்கள்");
  String get moveMapHint => _p("Move the map to the property", "සිතියම දේපළ තියෙන තැනට අදින්න", "வரைபடத்தை சொத்து இருக்கும் இடத்துக்கு நகர்த்துங்கள்");
  String get confirmLocation => _p("Confirm location", "ස්ථානය තහවුරු කරන්න", "இடத்தை உறுதி செய்");
  String get locGpsOff => _p("Location (GPS) is turned off. Turn it on and try again.", "ස්ථානය (GPS) ඕෆ් කරලා තියෙන්නේ. ඔන් කරලා නැවත උත්සාහ කරන්න.", "இருப்பிடம் (GPS) அணைந்துள்ளது. இயக்கி மீண்டும் முயற்சிக்கவும்.");
  String get locDenied => _p("Location permission was denied.", "ස්ථානය භාවිතයට අවසර දුන්නේ නැහැ.", "இருப்பிட அனுமதி மறுக்கப்பட்டது.");
  String get locBlocked => _p("Location permission is blocked. Allow it in the app settings.", "ස්ථාන අවසරය අවහිර කරලා. ඇප් සැකසුම් (settings) වලින් අවසර දෙන්න.", "இருப்பிட அனுமதி தடுக்கப்பட்டுள்ளது. ஆப் செட்டிங்ஸில் அனுமதியுங்கள்.");
  String get locNoFix => _p("Could not get a GPS fix. Go outdoors or near a window and try again.", "GPS සංඥාව ගන්න බැරි වුණා. එළියට හෝ ජනේලයක් ළඟට ගිහින් නැවත උත්සාහ කරන්න.", "GPS சிக்னல் கிடைக்கவில்லை. வெளியே அல்லது ஜன்னல் அருகே சென்று மீண்டும் முயற்சிக்கவும்.");
  String get settings => _p("Settings", "සැකසුම්", "செட்டிங்ஸ்");
  String get shareProperty => _p("Share property", "දේපළ බෙදාගන්න", "சொத்தைப் பகிர்");
  String get phoneNeverShared => _p("The owner's phone number is never shared.", "අයිතිකරුගේ දුරකථන අංකය කවදාවත් share වෙන්නෙ නැහැ.", "உரிமையாளரின் போன் எண் ஒருபோதும் share ஆகாது.");
  String get detailsOnly => _p("Details only", "විස්තර විතරයි", "விவரங்கள் மட்டும்");
  String get detailsOnlySub => _p("Price, location, map link and description", "මිල, ස්ථානය, සිතියම් ලින්ක් එක සහ විස්තරය", "விலை, இடம், வரைபட இணைப்பு, விவரம்");
  String get detailsPhotos => _p("Details + photos", "විස්තර + ෆොටෝ", "விவரங்கள் + போட்டோ");
  String get detailsVideos => _p("Details + videos", "විස්තර + වීඩියෝ", "விவரங்கள் + வீடியோ");
  String get detailsPhotosVideos => _p("Details + photos + videos", "විස්තර + ෆොටෝ + වීඩියෝ", "விவரங்கள் + போட்டோ + வீடியோ");
  String photosFirst(int a, int b, String size) => _p("First $a of $b photos · $size", "ෆොටෝ $bන් මුල් $a · $size", "$b போட்டோவில் முதல் $a · $size");
  String photosCount(int n, String size) => _i == 0 ? (n == 1 ? "$n photo · $size" : "$n photos · $size") : _i == 1 ? "ෆොටෝ $n · $size" : "$n போட்டோ · $size";
  String videosCount(int n, String size) => _i == 0 ? (n == 1 ? "$n video · $size in total" : "$n videos · $size in total") : _i == 1 ? "වීඩියෝ $n · මුළු එකතුව $size" : "$n வீடியோ · மொத்தம் $size";
  String tooLarge(String size) => _p("Too large ($size). Share the videos from your gallery instead.", "ලොකු වැඩියි ($size). වීඩියෝ ගැලරියෙන් කෙලින්ම share කරගන්න.", "மிகப் பெரியது ($size). வீடியோக்களை கேலரியிலிருந்தே share செய்யுங்கள்.");
  String get addCaption => _p("Add details as caption", "විස්තර caption එකක් විදිහට දාන්න", "விவரங்களை தலைப்பாகச் சேர்");
  String get captionHelp => _p("Off (best for WhatsApp): photos go alone and the details are copied to paste. On: sent together, but some apps drop the photos. Depends on that app", "ඕෆ් (WhatsApp වලට හොඳම): ෆොටෝ වෙනම යනවා, විස්තර කොපි වෙනවා — පේස්ට් කරන්න. ඔන්: එකට යනවා, ඒත් සමහර ඇප් වල ෆොටෝ නොයා යන්න පුළුවන්. ඒක ඒ ඇප් එක අනුව වෙනස් වෙනවා.", "ஆஃப் (WhatsApp-க்கு சிறந்தது): போட்டோக்கள் தனியாகப் போகும், விவரங்கள் காபி ஆகும் — பேஸ்ட் செய்யுங்கள். ஆன்: ஒன்றாகப் போகும், ஆனால் சில ஆப்களில் போட்டோக்கள் விடுபடலாம். அது அந்த ஆப்பைப் பொறுத்தது.");
  String get detailsCopied => _p("Details copied. Long-press the message box to paste them as the caption.", "විස්තර කොපි වුණා. මැසේජ් බොක්ස් එක ඔබාගෙන සිටලා පේස්ට් කරන්න.", "விவரங்கள் காபி ஆனது. மெசேஜ் பெட்டியை அழுத்திப் பிடித்து பேஸ்ட் செய்யுங்கள்.");
  String get shareFailed => _p("Could not open the share sheet", "බෙදාගැනීමේ මෙනුව විවෘත කරන්න බැරි වුණා", "பகிர்வு திரையைத் திறக்க முடியவில்லை");
  String sharedVia(String app) => _p("Shared via $app", "$app හරහා බෙදාගත්තා", "$app மூலம் பகிரப்பட்டது");
  String shareBedrooms(int n) => _i == 0 ? (n == 1 ? "$n bedroom" : "$n bedrooms") : _i == 1 ? "නිදන කාමර $n" : "$n படுக்கையறை";
  String shareBathrooms(int n) => _i == 0 ? (n == 1 ? "$n bathroom" : "$n bathrooms") : _i == 1 ? "නාන කාමර $n" : "$n குளியலறை";

  static const _dyn = <String, List<String>>{
    "type_house": ["House", "නිවස", "வீடு"],
    "type_apartment": ["Apartment", "මහල් නිවාසය", "அடுக்குமாடி குடியிருப்பு"],
    "type_bungalow": ["Bungalow", "බංගලාව", "பங்களா"],
    "type_villa": ["Villa", "විලා", "வில்லா"],
    "type_studio": ["Studio / Bedsit", "ස්ටූඩියෝ / බෙඩ්සිට්", "ஸ்டுடியோ / பெட்சிட்"],
    "type_annex": ["Annex", "ඇනෙක්ස්", "அனெக்ஸ்"],
    "type_boarding_room": ["Room / Boarding Place", "කාමරය / බෝඩිම", "அறை / போர்டிங்"],
    "type_bare_land": ["Bare Land", "හිස් ඉඩම", "வெற்று நிலம்"],
    "type_land_with_house": ["Land with House", "ගෙයක් සහිත ඉඩම", "வீட்டுடன் கூடிய நிலம்"],
    "type_beachfront_land": ["Beachfront Land", "මුහුදු බඩ ඉඩම", "கடற்கரை நிலம்"],
    "type_waterfront_land": ["Waterfront Land", "ජලාශයක් ලග ඉඩම", "நீர்த்தேக்கம் அருகிலுள்ள நிலம்"],
    "type_coconut_land": ["Coconut Land", "පොල් ඉඩම", "தென்னை நிலம்"],
    "type_tea_land": ["Tea Land", "තේ ඉඩම", "தேயிலை நிலம்"],
    "type_rubber_land": ["Rubber Land", "රබර් ඉඩම", "ரப்பர் நிலம்"],
    "type_cinnamon_land": ["Cinnamon Land", "කුරුඳු ඉඩම", "கறுவா நிலம்"],
    "type_paddy_land": ["Paddy (Rice) Land", "කුඹුර / වී ඉඩම", "வயல் நிலம்"],
    "type_cultivated_land": ["General Cultivated Land", "වගා ඉඩම", "விவசாய நிலம்"],
    "type_office_space": ["Office Space", "කාර්යාල ඉඩ", "அலுவலக இடம்"],
    "type_commercial_building": ["Commercial Building", "වාණිජ ගොඩනැගිල්ල", "வணிகக் கட்டிடம்"],
    "type_shop": ["Shop / Retail Space", "කඩය / කඩ කාමරය", "கடை"],
    "type_warehouse": ["Warehouse / Storage", "ගබඩාව", "கிடங்கு"],
    "type_hotel": ["Hotel / Guest House", "හෝටලය / ගෙස්ට් හවුස්", "ஹோட்டல் / கெஸ்ட் ஹவுஸ்"],
    "types_house": ["Houses", "නිවාස", "வீடுகள்"],
    "types_apartment": ["Apartments", "මහල් නිවාස", "அடுக்குமாடி குடியிருப்புகள்"],
    "types_bungalow": ["Bungalows", "බංගලා", "பங்களாக்கள்"],
    "types_villa": ["Villas", "විලා", "வில்லாக்கள்"],
    "types_studio": ["Studios / Bedsits", "ස්ටූඩියෝ / බෙඩ්සිට්", "ஸ்டுடியோ / பெட்சிட்கள்"],
    "types_annex": ["Annexes", "ඇනෙක්ස්", "அனெக்ஸ்கள்"],
    "types_boarding_room": ["Rooms / Boarding Places", "කාමර / බෝඩිම්", "அறைகள் / போர்டிங்குகள்"],
    "types_bare_land": ["Bare Lands", "හිස් ඉඩම්", "வெற்று நிலங்கள்"],
    "types_land_with_house": ["Lands with Houses", "ගෙවල් සහිත ඉඩම්", "வீட்டுடன் கூடிய நிலங்கள்"],
    "types_beachfront_land": ["Beachfront Lands", "මුහුදු බඩ ඉඩම්", "கடற்கரை நிலங்கள்"],
    "types_waterfront_land": ["Waterfront Lands", "ජලාශයක් ලග ඉඩම්", "நீர்த்தேக்கம் அருகிலுள்ள நிலங்கள்"],
    "types_coconut_land": ["Coconut Lands", "පොල් ඉඩම්", "தென்னை நிலங்கள்"],
    "types_tea_land": ["Tea Lands", "තේ ඉඩම්", "தேயிலை நிலங்கள்"],
    "types_rubber_land": ["Rubber Lands", "රබර් ඉඩම්", "ரப்பர் நிலங்கள்"],
    "types_cinnamon_land": ["Cinnamon Lands", "කුරුඳු ඉඩම්", "கறுவா நிலங்கள்"],
    "types_paddy_land": ["Paddy (Rice) Lands", "කුඹුරු / වී ඉඩම්", "வயல் நிலங்கள்"],
    "types_cultivated_land": ["General Cultivated Lands", "වගා ඉඩම්", "விவசாய நிலங்கள்"],
    "types_office_space": ["Office Spaces", "කාර්යාල ඉඩ", "அலுவலக இடங்கள்"],
    "types_commercial_building": ["Commercial Buildings", "වාණිජ ගොඩනැගිලි", "வணிகக் கட்டிடங்கள்"],
    "types_shop": ["Shops / Retail Spaces", "කඩ / කඩ කාමර", "கடைகள்"],
    "types_warehouse": ["Warehouses / Storage", "ගබඩා", "கிடங்குகள்"],
    "types_hotel": ["Hotels / Guest Houses", "හෝටල් / ගෙස්ට් හවුස්", "ஹோட்டல்கள் / கெஸ්ட் ஹவுஸ்கள்"],
    "group_residential": ["Residential", "නේවාසික", "குடியிருப்பு"],
    "group_land": ["Land", "ඉඩම්", "நிலம்"],
    "group_commercial": ["Commercial", "වාණිජ", "வணிகம்"],
    "listing_sale": ["For Sale", "විකිණීමට", "விற்பனைக்கு"],
    "listing_rent": ["For Rent", "කුලියට", "வாடகைக்கு"],
    "listing_lease": ["For Lease", "බදුවට", "குத்தகைக்கு"],
    "unit_total": ["Total", "මුළු මුදල", "மொத்தம்"],
    "unit_per_perch": ["Per perch", "පර්චස් එකකට", "ஒரு பேர்ச்சுக்கு"],
    "unit_per_month": ["Per month", "මාසයකට", "மாதத்திற்கு"],
    "unit_per_acre": ["Per acre", "අක්කරයකට", "ஒரு ஏக்கருக்கு"],
    "suffix_per_perch": [" / perch", " / පර්චස් එකකට", " / பேர்ச்"],
    "suffix_per_month": [" / month", " / මාසයකට", " / மாதம்"],
    "suffix_per_acre": [" / acre", " / අක්කරයකට", " / ஏக்கர்"],
    "land_perches": ["Perches", "පර්චස්", "பேர்ச்"],
    "land_acres": ["Acres", "අක්කර", "ஏக்கர்"],
    "landshort_perches": ["p", "පර්.", "பே."],
    "landshort_acres": ["ac", "අක්.", "ஏக்."],
    "status_available": ["Available", "ලබාගත හැක", "கிடைக்கும்"],
    "status_reserved": ["Reserved", "වෙන්කර ඇත", "முன்பதிவு"],
    "status_sold": ["Sold / Rented", "විකුණා ඇත / කුලියට දී ඇත", "விற்கப்பட்டது / வாடகைக்கு விடப்பட்டது"],
    "sort_newest": ["Newest first", "අලුත්ම මුලින්", "புதியவை முதலில்"],
    "sort_oldest": ["Oldest first", "පරණම මුලින්", "பழையவை முதலில்"],
    "sort_priceLow": ["Price: low to high", "මිල: අඩුවෙන් වැඩියට", "விலை: குறைவு → அதிகம்"],
    "sort_priceHigh": ["Price: high to low", "මිල: වැඩියෙන් අඩුවට", "விலை: அதிகம் → குறைவு"],
    "district_Ampara": ["Ampara", "අම්පාර", "அம்பாறை"],
    "district_Anuradhapura": ["Anuradhapura", "අනුරාධපුරය", "அனுராதபுரம்"],
    "district_Badulla": ["Badulla", "බදුල්ල", "பதுளை"],
    "district_Batticaloa": ["Batticaloa", "මඩකලපුව", "மட்டக்களப்பு"],
    "district_Colombo": ["Colombo", "කොළඹ", "கொழும்பு"],
    "district_Galle": ["Galle", "ගාල්ල", "காலி"],
    "district_Gampaha": ["Gampaha", "ගම්පහ", "கம்பஹா"],
    "district_Hambantota": ["Hambantota", "හම්බන්තොට", "அம்பாந்தோட்டை"],
    "district_Jaffna": ["Jaffna", "යාපනය", "யாழ்ப்பாணம்"],
    "district_Kalutara": ["Kalutara", "කළුතර", "களுத்துறை"],
    "district_Kandy": ["Kandy", "මහනුවර", "கண்டி"],
    "district_Kegalle": ["Kegalle", "කෑගල්ල", "கேகாலை"],
    "district_Kilinochchi": ["Kilinochchi", "කිලිනොච්චිය", "கிளிநொச்சி"],
    "district_Kurunegala": ["Kurunegala", "කුරුණෑගල", "குருணாகல்"],
    "district_Mannar": ["Mannar", "මන්නාරම", "மன்னார்"],
    "district_Matale": ["Matale", "මාතලේ", "மாத்தளை"],
    "district_Matara": ["Matara", "මාතර", "மாத்தறை"],
    "district_Monaragala": ["Monaragala", "මොණරාගල", "மொனராகலை"],
    "district_Mullaitivu": ["Mullaitivu", "මුලතිව්", "முல்லைத்தீவு"],
    "district_Nuwara Eliya": ["Nuwara Eliya", "නුවරඑළිය", "நுவரெலியா"],
    "district_Polonnaruwa": ["Polonnaruwa", "පොළොන්නරුව", "பொலன்னறுவை"],
    "district_Puttalam": ["Puttalam", "පුත්තලම", "புத்தளம்"],
    "district_Ratnapura": ["Ratnapura", "රත්නපුර", "இரத்தினபுரி"],
    "district_Trincomalee": ["Trincomalee", "ත්‍රිකුණාමලය", "திருகோணமலை"],
    "district_Vavuniya": ["Vavuniya", "වවුනියාව", "வவுனியா"],
  };
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) => const ['en', 'si', 'ta'].contains(locale.languageCode);

  @override
  Future<AppStrings> load(Locale locale) => SynchronousFuture(AppStrings(locale));

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppStrings> old) => false;
}
