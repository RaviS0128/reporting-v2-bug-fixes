import 'package:flutter/material.dart';

import '../components/cTextFormFeild.dart';
import '../constants/cColors.dart';
import '../modals/reporting_res/get_to_whome_res.dart';
import '../resourses/text_styles.dart';
import '../utils/display_utils.dart';

class WithWhomDialog{

  static TextEditingController searchController = TextEditingController();

  static List<GetWhomeData> options = [];
  static String selectData="";




  static Future show(BuildContext context) {
    // var size = list_option.length;



    return showDialog(
        barrierDismissible: false,
        context: context,
        builder: (ctx) => StatefulBuilder(builder: (context, setState) {

           getList(){
            return
               searchController.text.isEmpty?options:
              options.where((item)=>item.withwhom!.toUpperCase().contains(searchController.text.toUpperCase())).toList();
          }
          return AlertDialog(
            shadowColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(
                horizontal: 0,
                vertical: getHeight(context) * 0.01),
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(10.0))),
            contentPadding: EdgeInsets.zero,
            content: Container(
              height: 400,
              width: getWidth(context)*0.8,

              padding: EdgeInsets.all(5.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 1,
                    child: Container(
                        margin: EdgeInsets.only(top: 5,bottom: 5),
                        child: Text("Select Person",style: TextStyles.getHeadline20(),)),),
                  Expanded(
                    flex: 2,
                    child: CTextFormField(
                      keyboardType: TextInputType.text,
                      controller: searchController,
                      hintText: 'Search',
                      onChanged: ((value){
                        setState((){});

                      }),
                      suffixIcon: Icon(Icons.search),
                      borderRadius: 8.0,
                      borderSide: BorderSide(color: cblueColor),
                      maxLines: 1,

                    ),
                  ),
                  Expanded(
                    flex: 7,
                    child: Container(
                      child: ListView.builder(

                          shrinkWrap: true,
                          itemCount: getList().length,
                          itemBuilder: (context,index){
                            return InkWell(
                              onTap: (){
                                selectData=getList()[index].withwhom!;
                                print("Select >> withwhom ${getList()[index].withwhom}");

                                Navigator.pop(context,getList()[index].withwhom);
                              },
                              child: Card(
                                color: Colors.white,

                                child: Container(
                                    padding: EdgeInsets.all(10.0),
                                    child: Text(getList()[index].withwhom!,style: TextStyle(color: Colors.black, fontSize: 18,fontWeight: FontWeight.w400),)),
                              ),
                            );
                          }),

                    )
                  ),

                  ElevatedButton(style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(Colors.blue)),
                    onPressed: () {Navigator.pop(context); },


                    child: Text(
                      "Close",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),



                ],
              ),


               ),
          );
        })).then((value) {
      return value;
    });
  }

}
