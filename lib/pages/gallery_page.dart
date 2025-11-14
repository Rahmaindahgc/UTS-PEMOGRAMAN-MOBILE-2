import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import '../controllers/photo_controller.dart';

class GalleryPage extends StatelessWidget {
  GalleryPage({super.key});
  final controller = Get.put(PhotoController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ==================== HEADER ====================
          SliverAppBar(
            pinned: true,
            backgroundColor: Colors.black,
            elevation: 0,
            expandedHeight: 60,
            flexibleSpace: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Galeri",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {},
                        child: const Text(
                          "Pilih",
                          style: TextStyle(color: Colors.blue, fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.account_circle,
                        color: Colors.white,
                        size: 30,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ==================== ISI ====================
          SliverList(
            delegate: SliverChildListDelegate([
              _sectionGrid("Semua Foto", controller.allPhotos),

              /// 👉 BAGIAN BARU: RECENT HORIZONTAL
              _sectionHorizontal(
                "Beberapa Hari Terakhir",
                controller.recentPhotos,
              ),

              _peopleSection(controller.peoplePhotos),
              _pinnedSection(),
              const SizedBox(height: 40),
            ]),
          ),
        ],
      ),
    );
  }

  // ====================================================
  //                  GRID 3 KOLOM (DEFAULT)
  // ====================================================
  Widget _sectionGrid(String title, List<String> photos) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 10),

          // Grid aman tanpa overflow
          Obx(
            () => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: photos.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                childAspectRatio: 1,
              ),
              itemBuilder: (_, i) => _photoTile(photos[i]),
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  //     BAGIAN “Beberapa Hari Terakhir” → HORIZONTAL
  // ====================================================
  Widget _sectionHorizontal(String title, List<String> photos) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 10),

          SizedBox(
            height: 150,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              itemBuilder: (_, i) {
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          photos[i],
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "10 Nov 2025",
                        style: TextStyle(color: Colors.grey, fontSize: 11),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  //                      TILE FOTO
  // ====================================================
  Widget _photoTile(String path, {bool large = false}) {
    final isVideo = path.endsWith(".mp4");

    return GestureDetector(
      onTap: () => _showFullMedia(path),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: isVideo
                ? FutureBuilder(
                    future: _getVideoThumbnail(path),
                    builder: (_, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done &&
                          snapshot.hasData) {
                        return snapshot.data!;
                      }
                      return Container(
                        height: large ? 180 : 120,
                        width: double.infinity,
                        color: Colors.black26,
                        child: const Icon(
                          Icons.play_circle_fill,
                          color: Colors.white70,
                          size: 40,
                        ),
                      );
                    },
                  )
                : Image.asset(
                    path,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: large ? 180 : 120,
                  ),
          ),

          // ❤️ BUTTON FAVORIT
          Positioned(
            top: 5,
            right: 5,
            child: Obx(() {
              final loved = controller.isLoved(path);
              return GestureDetector(
                onTap: () => controller.toggleLove(path),
                child: Icon(
                  Icons.favorite,
                  color: loved ? Colors.red : Colors.white54,
                  size: 20,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Future<Widget> _getVideoThumbnail(String path) async {
    final c = VideoPlayerController.asset(path);
    await c.initialize();
    c.setVolume(0);
    c.pause();
    return AspectRatio(aspectRatio: c.value.aspectRatio, child: VideoPlayer(c));
  }

  // ====================================================
  //                       ORANG
  // ====================================================
  Widget _peopleSection(List<String> people) {
    if (people.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Orang",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(flex: 2, child: _photoTile(people[0], large: true)),
              const SizedBox(width: 6),
              Expanded(
                flex: 3,
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 4,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                  ),
                  itemBuilder: (_, i) => _photoTile(people[i + 1]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ====================================================
  //                  KOLEKSI DIPIN
  // ====================================================
  Widget _pinnedSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Koleksi yang Dipin",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 10),

          SizedBox(
            height: 130,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _albumTile("Favorit", Icons.favorite, controller.favPhotos),
                _albumTile(
                  "Baru Disimpan",
                  Icons.photo,
                  controller.recentPhotos,
                ),
                _albumTile(
                  "Tangkapan Layar",
                  Icons.screenshot,
                  controller.ssPhotos,
                ),
                _albumTile("Video", Icons.videocam, controller.videoFiles),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _albumTile(String title, IconData icon, List<String> photos) {
    String? first = photos.isNotEmpty ? photos.first : null;

    return GestureDetector(
      onTap: () => _openAlbum(photos, title),
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: first == null
                      ? Container(width: 120, height: 90, color: Colors.grey)
                      : first.endsWith(".mp4")
                      ? Container(
                          width: 120,
                          height: 90,
                          color: Colors.black26,
                          child: const Icon(
                            Icons.play_circle_fill,
                            color: Colors.white,
                            size: 40,
                          ),
                        )
                      : Image.asset(
                          first,
                          width: 120,
                          height: 90,
                          fit: BoxFit.cover,
                        ),
                ),
                Positioned(
                  top: 6,
                  left: 6,
                  child: Icon(icon, color: Colors.white, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ====================================================
  //                  BUKA ALBUM
  // ====================================================
  void _openAlbum(List<String> photos, String title) {
    Get.to(
      () => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: Text(title, style: const TextStyle(color: Colors.white)),
        ),
        body: Padding(
          padding: const EdgeInsets.all(12),
          child: GridView.builder(
            itemCount: photos.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemBuilder: (_, i) => _photoTile(photos[i]),
          ),
        ),
      ),
    );
  }

  // ====================================================
  //                  FULLSCREEN FOTO / VIDEO
  // ====================================================
  void _showFullMedia(String path) {
    if (path.endsWith(".mp4")) {
      Get.dialog(VideoDialog(videoPath: path));
      return;
    }

    Get.dialog(
      Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(10),
        child: Stack(
          children: [
            Center(child: InteractiveViewer(child: Image.asset(path))),
            Positioned(
              bottom: 20,
              right: 20,
              child: Obx(() {
                final loved = controller.isLoved(path);
                return FloatingActionButton(
                  backgroundColor: Colors.black54,
                  onPressed: () => controller.toggleLove(path),
                  child: Icon(
                    Icons.favorite,
                    color: loved ? Colors.red : Colors.white,
                  ),
                );
              }),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Get.back(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ====================================================
//                       VIDEO DIALOG
// ====================================================
class VideoDialog extends StatefulWidget {
  final String videoPath;
  const VideoDialog({super.key, required this.videoPath});

  @override
  State<VideoDialog> createState() => _VideoDialogState();
}

class _VideoDialogState extends State<VideoDialog> {
  late VideoPlayerController _controller;
  bool ready = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.videoPath)
      ..initialize().then((_) {
        setState(() => ready = true);
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.all(10),
      child: Stack(
        children: [
          Center(
            child: ready
                ? AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: VideoPlayer(_controller),
                  )
                : const CircularProgressIndicator(color: Colors.white),
          ),
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: IconButton(
              icon: Icon(
                _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
                size: 40,
              ),
              onPressed: () {
                setState(() {
                  _controller.value.isPlaying
                      ? _controller.pause()
                      : _controller.play();
                });
              },
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Get.back(),
            ),
          ),
        ],
      ),
    );
  }
}
