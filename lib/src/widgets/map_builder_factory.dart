import 'dart:io' show Platform; 
import 'package:flutter/foundation.dart';
import 'android_service.dart';
import 'desktop_service.dart';

import 'web_service.dart';
import 'package:proyectoflutter7/maps/map_builder_base.dart';


class MapBuilderFactory {
  static MapBuilderBase create(){
    if (kIsWeb) return MapBuilderWeb();

     if (Platform.isAndroid) return MapBuilderAndroid();
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS){
      return MapBuilderDesktop();
    }
     return MapBuilderWeb(); //
  }
  
}