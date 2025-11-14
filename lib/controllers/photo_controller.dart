import 'package:get/get.dart';

class PhotoController extends GetxController {
  final RxList<String> recentPhotos = <String>[].obs;
  final RxList<String> favPhotos = <String>[].obs;
  final RxList<String> peoplePhotos = <String>[].obs;
  final RxList<String> ssPhotos = <String>[].obs;
  final RxList<String> videoFiles = <String>[].obs;
  final RxSet<String> lovedPhotos = <String>{}.obs;

  final RxList<String> allPhotos = <String>[].obs;

  @override
  void onInit() {
    super.onInit();

    recentPhotos.addAll([
      'assets/images/bht/bht1.jpg',
      'assets/images/bht/bht2.jpg',
      'assets/images/bht/bht3.jpg',
      'assets/images/bht/bht4.jpg',
      'assets/images/bht/bht5.jpg',
      'assets/images/bht/bht6.jpg',
      'assets/images/bht/bht7.jpg',
    ]);

    favPhotos.addAll([
      'assets/images/fav/fav1.jpg',
      'assets/images/fav/fav2.jpg',
      'assets/images/fav/fav3.jpg',
    ]);

    peoplePhotos.addAll([
      'assets/images/orang/orang1.jpg',
      'assets/images/orang/orang2.jpg',
      'assets/images/orang/orang3.jpg',
      'assets/images/orang/orang4.jpg',
      'assets/images/orang/orang5.jpg',
      'assets/images/orang/orang6.jpg',
      'assets/images/orang/orang7.jpg',
      'assets/images/orang/orang8.jpg',
    ]);

    ssPhotos.addAll([
      'assets/images/ss/ss1.jpg',
      'assets/images/ss/ss2.jpg',
      'assets/images/ss/ss3.jpg',
      'assets/images/ss/ss4.jpg',
      'assets/images/ss/ss5.jpg',
    ]);

    videoFiles.addAll([
      'assets/images/video/video1.mp4',
      'assets/images/video/video2.mp4',
    ]);

    allPhotos.addAll([
      ...recentPhotos,
      ...favPhotos,
      ...peoplePhotos,
      ...ssPhotos,
    ]);
  }

  void toggleLove(String path) {
    if (lovedPhotos.contains(path)) {
      lovedPhotos.remove(path);
      favPhotos.remove(path);
    } else {
      lovedPhotos.add(path);
      if (!favPhotos.contains(path)) favPhotos.add(path);
    }
  }

  bool isLoved(String path) => lovedPhotos.contains(path);
}
