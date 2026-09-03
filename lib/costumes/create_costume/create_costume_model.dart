import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications_util.dart';
import '/components/costume_loading_state/costume_loading_state_widget.dart';
import '/costumes/outfit1/outfit1_widget.dart';
import '/costumes/outfit2/outfit2_widget.dart';
import '/costumes/outfit3/outfit3_widget.dart';
import '/costumes/outfit4/outfit4_widget.dart';
import '/costumes/outfit5/outfit5_widget.dart';
import '/costumes/outfit6/outfit6_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import '/index.dart';
import 'create_costume_widget.dart' show CreateCostumeWidget;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class CreateCostumeModel extends FlutterFlowModel<CreateCostumeWidget> {
  ///  Local state fields for this page.

  List<String> outfitLinks = [];
  void addToOutfitLinks(String item) => outfitLinks.add(item);
  void removeFromOutfitLinks(String item) => outfitLinks.remove(item);
  void removeAtIndexFromOutfitLinks(int index) => outfitLinks.removeAt(index);
  void insertAtIndexInOutfitLinks(int index, String item) =>
      outfitLinks.insert(index, item);
  void updateOutfitLinksAtIndex(int index, Function(String) updateFn) =>
      outfitLinks[index] = updateFn(outfitLinks[index]);

  List<String> shoeLinks = [];
  void addToShoeLinks(String item) => shoeLinks.add(item);
  void removeFromShoeLinks(String item) => shoeLinks.remove(item);
  void removeAtIndexFromShoeLinks(int index) => shoeLinks.removeAt(index);
  void insertAtIndexInShoeLinks(int index, String item) =>
      shoeLinks.insert(index, item);
  void updateShoeLinksAtIndex(int index, Function(String) updateFn) =>
      shoeLinks[index] = updateFn(shoeLinks[index]);

  List<String> hair = [];
  void addToHair(String item) => hair.add(item);
  void removeFromHair(String item) => hair.remove(item);
  void removeAtIndexFromHair(int index) => hair.removeAt(index);
  void insertAtIndexInHair(int index, String item) => hair.insert(index, item);
  void updateHairAtIndex(int index, Function(String) updateFn) =>
      hair[index] = updateFn(hair[index]);

  List<String> makeup = [];
  void addToMakeup(String item) => makeup.add(item);
  void removeFromMakeup(String item) => makeup.remove(item);
  void removeAtIndexFromMakeup(int index) => makeup.removeAt(index);
  void insertAtIndexInMakeup(int index, String item) =>
      makeup.insert(index, item);
  void updateMakeupAtIndex(int index, Function(String) updateFn) =>
      makeup[index] = updateFn(makeup[index]);

  List<String> makeupLinks = [];
  void addToMakeupLinks(String item) => makeupLinks.add(item);
  void removeFromMakeupLinks(String item) => makeupLinks.remove(item);
  void removeAtIndexFromMakeupLinks(int index) => makeupLinks.removeAt(index);
  void insertAtIndexInMakeupLinks(int index, String item) =>
      makeupLinks.insert(index, item);
  void updateMakeupLinksAtIndex(int index, Function(String) updateFn) =>
      makeupLinks[index] = updateFn(makeupLinks[index]);

  List<String> hairLinks = [];
  void addToHairLinks(String item) => hairLinks.add(item);
  void removeFromHairLinks(String item) => hairLinks.remove(item);
  void removeAtIndexFromHairLinks(int index) => hairLinks.removeAt(index);
  void insertAtIndexInHairLinks(int index, String item) =>
      hairLinks.insert(index, item);
  void updateHairLinksAtIndex(int index, Function(String) updateFn) =>
      hairLinks[index] = updateFn(hairLinks[index]);

  List<String> notes = [];
  void addToNotes(String item) => notes.add(item);
  void removeFromNotes(String item) => notes.remove(item);
  void removeAtIndexFromNotes(int index) => notes.removeAt(index);
  void insertAtIndexInNotes(int index, String item) =>
      notes.insert(index, item);
  void updateNotesAtIndex(int index, Function(String) updateFn) =>
      notes[index] = updateFn(notes[index]);

  List<String> costumes = [];
  void addToCostumes(String item) => costumes.add(item);
  void removeFromCostumes(String item) => costumes.remove(item);
  void removeAtIndexFromCostumes(int index) => costumes.removeAt(index);
  void insertAtIndexInCostumes(int index, String item) =>
      costumes.insert(index, item);
  void updateCostumesAtIndex(int index, Function(String) updateFn) =>
      costumes[index] = updateFn(costumes[index]);

  String? concept;

  List<String> accessLinks = [];
  void addToAccessLinks(String item) => accessLinks.add(item);
  void removeFromAccessLinks(String item) => accessLinks.remove(item);
  void removeAtIndexFromAccessLinks(int index) => accessLinks.removeAt(index);
  void insertAtIndexInAccessLinks(int index, String item) =>
      accessLinks.insert(index, item);
  void updateAccessLinksAtIndex(int index, Function(String) updateFn) =>
      accessLinks[index] = updateFn(accessLinks[index]);

  List<String> accessories = [];
  void addToAccessories(String item) => accessories.add(item);
  void removeFromAccessories(String item) => accessories.remove(item);
  void removeAtIndexFromAccessories(int index) => accessories.removeAt(index);
  void insertAtIndexInAccessories(int index, String item) =>
      accessories.insert(index, item);
  void updateAccessoriesAtIndex(int index, Function(String) updateFn) =>
      accessories[index] = updateFn(accessories[index]);

  bool hasLoaded = false;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - Create Document] action in createCostume widget.
  CostumesRecord? newCostume;
  // State field(s) for Carousel widget.
  CarouselSliderController? carouselController;
  int carouselCurrentIndex = 0;

  // Model for outfit1 component.
  late Outfit1Model outfit1Model;
  // Model for outfit2 component.
  late Outfit2Model outfit2Model;
  // Model for outfit3 component.
  late Outfit3Model outfit3Model;
  // Model for outfit4 component.
  late Outfit4Model outfit4Model;
  // Model for outfit5 component.
  late Outfit5Model outfit5Model;
  // Model for outfit6 component.
  late Outfit6Model outfit6Model;
  // Model for costume_loading_state component.
  late CostumeLoadingStateModel costumeLoadingStateModel;

  @override
  void initState(BuildContext context) {
    outfit1Model = createModel(context, () => Outfit1Model());
    outfit2Model = createModel(context, () => Outfit2Model());
    outfit3Model = createModel(context, () => Outfit3Model());
    outfit4Model = createModel(context, () => Outfit4Model());
    outfit5Model = createModel(context, () => Outfit5Model());
    outfit6Model = createModel(context, () => Outfit6Model());
    costumeLoadingStateModel =
        createModel(context, () => CostumeLoadingStateModel());
  }

  @override
  void dispose() {
    outfit1Model.dispose();
    outfit2Model.dispose();
    outfit3Model.dispose();
    outfit4Model.dispose();
    outfit5Model.dispose();
    outfit6Model.dispose();
    costumeLoadingStateModel.dispose();
  }
}
