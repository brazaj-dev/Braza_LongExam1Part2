import 'package:braza_advmobprog_longexam1/constants.dart';
import 'package:flutter/material.dart';
import 'package:braza_advmobprog_longexam1/widgets/custom_font.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:braza_advmobprog_longexam1/widgets/fullscreen_image_viewer.dart';

// Simple informational dialog
void customDialog(BuildContext context, {required title, required content}) {
  AlertDialog alertDialog = AlertDialog(
    title: CustomFont(text: title, fontSize: 18.sp),
    content: CustomFont(text: content, fontSize: 14.sp),
    actions: <Widget>[
      ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: FB_DARK_PRIMARY),
        onPressed: () => Navigator.of(context).pop(),
        child: CustomFont(text: 'OK', color: FB_TEXT_COLOR_WHITE),
      ),
    ],
  );

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return alertDialog;
    },
  );
}

void customOptionDialog(
  BuildContext context, {
  required title,
  required content,
  required Function onYes,
}) {
  AlertDialog alertDialog = AlertDialog(
    title: CustomFont(text: title, fontSize: 30.sp),
    content: CustomFont(text: content),
    actions: <Widget>[
      OutlinedButton(
        onPressed: () {
          Navigator.of(context).pop();
        },
        child: CustomFont(text: 'No'),
      ),
      ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: FB_DARK_PRIMARY,
          foregroundColor: Colors.white,
        ),
        onPressed: () {
          Navigator.of(context).pop();
          onYes();
        },
        child: CustomFont(text: 'Yes', color: FB_TEXT_COLOR_WHITE),
      ),
    ],
  );

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return alertDialog;
    },
  );
}

void customShowImageDialog(BuildContext context, {required imageUrl}) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return FullscreenImageViewer(imageUrl: imageUrl);
    },
  );
}
