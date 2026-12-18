// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appName => 'Melobi';

  @override
  String get stageTitle => 'Sân khấu';

  @override
  String get stageHint => 'Kéo bạn nhỏ lên sân khấu để vào ban nhạc.';

  @override
  String get bandPlay => 'Phát';

  @override
  String get bandStop => 'Dừng';

  @override
  String get joinBand => 'Vào ban nhạc';

  @override
  String get leaveBand => 'Rời ban nhạc';

  @override
  String get onStage => 'Đang trên sân khấu';

  @override
  String get openInstrument => 'Chơi nhạc cụ này';

  @override
  String get mascotHello => 'Chào bạn nhỏ!';

  @override
  String get mascotDrag => 'Kéo bạn lên sân khấu nhé!';

  @override
  String get mascotPlay => 'Bấm con dấu đỏ để chơi nhạc nào!';

  @override
  String get mascotTouch => 'Chạm vào bạn để chơi đàn nhé!';

  @override
  String get mascotName => 'Nốt nhạc Melobi';

  @override
  String get playerNeedHelp => 'Bạn có cần giúp không?';

  @override
  String get playerShowWhere => 'Chạm vào chỗ màu vàng nhé!';

  @override
  String get playerHelpLabel => 'Nhờ giúp đỡ';

  @override
  String get settings => 'Cài đặt';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get languageVi => 'Tiếng Việt';

  @override
  String get languageEn => 'English';

  @override
  String get adultMode => 'Chế độ người lớn';

  @override
  String get adultHoldHint => 'Nhấn giữ 3 giây để mở';

  @override
  String get freeScale => 'Chơi tự do';

  @override
  String get instrumentCard => 'Thẻ nhạc cụ';

  @override
  String get instrumentCardFact => 'Một câu chuyện ngắn về nhạc cụ sẽ ở đây.';

  @override
  String get playSound => 'Nghe thử';

  @override
  String get back => 'Quay lại';

  @override
  String get close => 'Đóng';

  @override
  String get pinEnter => 'Nhập mã PIN';

  @override
  String get pinCreate => 'Tạo mã PIN gồm 4 số';

  @override
  String get pinConfirm => 'Nhập lại mã PIN';

  @override
  String get pinWrong => 'Mã PIN chưa đúng';

  @override
  String get pinMismatch => 'Hai mã PIN không giống nhau';

  @override
  String get pinDelete => 'Xóa';

  @override
  String get pinChange => 'Đổi mã PIN';

  @override
  String get pinChanged => 'Đã đổi mã PIN';

  @override
  String get tempo => 'Nhịp độ';

  @override
  String get key => 'Giọng';

  @override
  String get scale => 'Thang âm';

  @override
  String get reverb => 'Vang';

  @override
  String get master => 'Âm lượng tổng';

  @override
  String get maxConnection => 'Kết nối Max';

  @override
  String get maxHost => 'Địa chỉ IP của máy chạy Max';

  @override
  String get scaleBac => 'Bắc';

  @override
  String get scaleNam => 'Nam';

  @override
  String get scaleTayNguyen => 'Tây Nguyên';

  @override
  String get scaleUnlocked => 'Tự do';

  @override
  String get hintSwipe => 'Chạm và vuốt ngón tay để chơi.';

  @override
  String get hintGotIt => 'Đã hiểu';

  @override
  String get instrumentPlaceholder => 'Nhạc cụ sẽ ở đây';

  @override
  String get openCard => 'Xem thẻ';

  @override
  String loadingProgress(int percent) {
    return 'Đã tải $percent%';
  }

  @override
  String get loading => 'Đang chuẩn bị nhạc cụ…';

  @override
  String get soundError => 'Không mở được âm thanh trên máy này.';

  @override
  String get volume => 'Âm lượng';

  @override
  String get save => 'Lưu';
}
