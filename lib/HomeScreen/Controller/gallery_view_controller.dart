import 'package:flutter/material.dart';
import 'package:idx_client_app/AppUtils/app_constant.dart';

import '../../Model/property_model.dart';

class GalleryViewController extends ChangeNotifier {
  List<Media> imageUrl = [];
  List<Media> videoUrl = [];
  List<Media> threeUrl = [];
  Map<int, List<Media>> galleryImageVideo = {0: [], 1: [], 2: []};

  GalleryViewController(this.imageUrl, this.videoUrl, this.threeUrl) {
    categorizeMedia(imageUrl);
  }

  int galleryTaber = 0;

  void setTaberValue(int index) {
    galleryTaber = index;
    notifyListeners();
  }

  void categorizeMedia(List<Media> mediaList) {
    galleryImageVideo[0]?.addAll(imageUrl);
    galleryImageVideo[0]?.addAll(videoUrl);
    galleryImageVideo[0]?.addAll(threeUrl);

    galleryImageVideo[1]?.addAll(videoUrl);
    galleryImageVideo[2]?.addAll(threeUrl);
    // for (var media in mediaList) {
    //   galleryImageVideo[0]?.add(media); // Add to "all media"
    //   galleryImageVideo[1]?.add(media);
    //   // switch (media.mediaCategory) {
    //   //   case 'Property Photo':
    //   //     galleryImageVideo[1]?.add(media); // Add to "photos"
    //   //     break;
    //   //   case 'Video':
    //   //     galleryImageVideo[2]?.add(media); // Add to "videos"
    //   //     break;
    //   // }
  }
}
