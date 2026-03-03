import 'package:flutter/material.dart';
import 'package:flutter_image_slideshow/flutter_image_slideshow.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import '../../../../config/app_colors.dart';
import '../../../../config/app_raduis.dart';
import '../../../../config/app_text_styles.dart';
import '../../../../config/base_url_config.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_drawer.dart';
import '../../../../core/widgets/custom_loading_widget.dart';
import '../../../../core/widgets/empty_data_widget.dart';
import '../../../../core/widgets/scroll_menu.dart';
import '../../../events/data/models/event_model.dart';
import '../../data/models/gallery_model.dart';
import '../manager/controllers/centrePartage_controller.dart';
import '../widgets/gallery_item_widget.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  late TabController _tabController;
  final RxString _selectedFilter = 'Tous'.obs;
  final RxBool _isGridView = true.obs;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CentrePartageController>();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Galerie',
        scaffoldKey: scaffoldKey,

      ),
      body: Column(
        children: [
          
          Obx(() {
            if (controller.gallery.isNotEmpty) {
              // Take first 5 images for the carousel
              final featuredItems = controller.gallery.take(5).toList();
              return Container(
                height: 200,
                width: double.infinity,
                margin: const EdgeInsets.symmetric(vertical: 16.0),
                child: ImageSlideshow(
                  width: double.infinity,
                  height: 200,
                  initialPage: 0,
                  indicatorColor: AppColors.primaryColor,
                  indicatorBackgroundColor: Colors.grey,
                  autoPlayInterval: 5000,
                  isLoop: true,
                  children: featuredItems.map((item) => _buildFeaturedItem(item)).toList(),
                ),
              );
            }
            return const SizedBox.shrink();
          }),

          // Gallery content
          Obx(() {
            if (controller.gallery.isEmpty) {
              return const Expanded(
                child: Center(
                  child: EmptyDataMessage(
                    title: 'Aucun élément trouvé dans la galerie.',
                  ),
                ),
              );
            }

            return Obx(() => _isGridView.value 
              ? _buildStaggeredGallery(controller.gallery)
              : _buildListGallery(controller.gallery));
          }),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryColor,
        onPressed: () {
          // Add action for uploading new content
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildFeaturedItem(GalleryModel item) => Stack(
      fit: StackFit.expand,
      children: [
        // Image
        CachedNetworkImage(
          imageUrl: '${BaseUrlConfig.baseUrlProduction}/${item.path}',
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            color: Colors.grey[300],
            child: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
              ),
            ),
          ),
          errorWidget: (context, url, error) => Container(
            color: Colors.grey[200],
            child: const Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
          ),
        ),

        // Gradient overlay
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withOpacity(0.7),
              ],
            ),
          ),
        ),

        // Title
        Positioned(
          bottom: 20,
          left: 20,
          right: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name ?? 'Sans titre',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (item.reserve?.nom != null)
                Text(
                  item.reserve!.nom!,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );

  Widget _buildStaggeredGallery(List<GalleryModel> data) => Expanded(
    child: Padding(
      padding: const EdgeInsets.all(10.0),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.8,
        ),
        itemCount: data.length,
        itemBuilder: (context, index) {
          final galleryItem = data[index];
          final isPortrait = index % 3 == 0;
          
          return GestureDetector(
            onTap: () {
              Get.toNamed('/gallery-detail', arguments: galleryItem);
            },
            child: Hero(
              tag: 'gallery_${galleryItem.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: isPortrait ? 280 : 180,
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Image
                      CachedNetworkImage(
                        imageUrl: '${BaseUrlConfig.baseUrlProduction}/${galleryItem.path}',
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey[300],
                          child: const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.image_not_supported, size: 30, color: Colors.grey),
                        ),
                      ),
                      
                      // Gradient overlay
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 60,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.7),
                              ],
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                galleryItem.name ?? 'Sans titre',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
  
  Widget _buildListGallery(List<GalleryModel> data) => Expanded(
    child: ListView.builder(
      padding: const EdgeInsets.all(10.0),
      itemCount: data.length,
      itemBuilder: (context, index) {
        final galleryItem = data[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: InkWell(
            onTap: () {
              Get.toNamed('/gallery-detail', arguments: galleryItem);
            },
            borderRadius: BorderRadius.circular(12),
            child: Row(
              children: [
                // Thumbnail
                Hero(
                  tag: 'gallery_${galleryItem.id}',
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: '${BaseUrlConfig.baseUrlProduction}/${galleryItem.path}',
                      height: 100,
                      width: 100,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[300],
                        child: const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey[200],
                        child: const Icon(Icons.image_not_supported, size: 30, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                
                // Details
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          galleryItem.name ?? 'Sans titre',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        if (galleryItem.reserve?.nom != null) ...[  
                          Row(
                            children: [
                              const Icon(
                                Icons.folder_outlined,
                                size: 16,
                                color: AppColors.primaryColor,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  galleryItem.reserve!.nom!,
                                  style: const TextStyle(
                                    color: AppColors.primaryColor,
                                    fontSize: 14,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                        ],
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              size: 14,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              galleryItem.createdAt != null
                                  ? '${galleryItem.createdAt!.day}/${galleryItem.createdAt!.month}/${galleryItem.createdAt!.year}'
                                  : 'Date inconnue',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
