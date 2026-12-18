import 'package:flutter/material.dart';
import 'package:reportingplush/utils/display_utils.dart';

import '../../constants/cColors.dart';
import '../../modals/ReportModel/reportresponse.dart';
import '../../resourses/text_styles.dart';
import '../../utils/local_storage_dart';
class Viewproductscreen extends StatefulWidget {
  List<Productreport>?  productreports =[];
  List<Giftreport>?  giftreports =[];
  List<Samplereport>?  samplereports =[];
   Viewproductscreen({super.key,required this.productreports,required this.giftreports,required this.samplereports});

  @override
  State<Viewproductscreen> createState() => _ViewproductscreenState();
}

class _ViewproductscreenState extends State<Viewproductscreen> {
  final companyLevel = Preferences.getCompanyLevel();

  var decoration =  BoxDecoration(
  color: Colors.blue,
  borderRadius: BorderRadius.circular(10.0)
  );

  int selectedIndex =0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: cblueColor,
        title: Text(
          'Product',
          style: TextStyles.getSubTital20(textColor: cWhiteColor),
        ),
        centerTitle: true,
        leading: InkWell(
          onTap: (){
            Navigator.pop(context);
          },
          child: Icon(
            Icons.arrow_back,
            color: cWhiteColor,
          ),
        ),
      ),
      body: Container(
        height: getHeight(context),
        width: getWidth(context),
        color: Colors.white54,
        child: SingleChildScrollView(
          child: Column(
            children: [
              
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.0),
                    border: Border.all(color: Colors.black.withOpacity(0.5))
                  ),
                  child: Row(
                    children: [
                      Expanded(child: InkWell(
                        onTap: (){
                          setState(() {
                            selectedIndex=0;
                          });
                        },
                        child: Container(
                            padding: EdgeInsets.all(10.0),

                            decoration:selectedIndex==0? decoration:null,
                            child: Center(child: Text("Product",style: TextStyle(color:selectedIndex==0? Colors.white:Colors.black),))),
                      )),
                      Expanded(child: InkWell(
                        onTap: (){
                          selectedIndex=1;
                          setState(() {

                          });
                        },
                        child: Container(
                            padding: EdgeInsets.all(10.0),
                            decoration:selectedIndex==1? decoration:null,
                            child: Center(child: Text("Gift",style: TextStyle(color:selectedIndex==1? Colors.white:Colors.black),))),
                      ),),
                      Expanded(child: InkWell(
                        onTap: (){
                          setState(() {
                            selectedIndex=2;
                            setState(() {

                            });
                          });
                        },
                        child: Container(
                            padding: EdgeInsets.all(10.0),
                            decoration:selectedIndex==2? decoration:null,
                            child: Center(child: Text("Sample",style: TextStyle(color:selectedIndex==2? Colors.white:Colors.black),))),
                      ),),
                    ],
                  ),
                ),
              ),
              Visibility(
                visible: selectedIndex==0,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.0),
                  width: getWidth(context),
                  child: ListView.builder(
                      itemCount: widget.productreports!.length,
                      shrinkWrap: true,
                      scrollDirection: Axis.vertical,
                      itemBuilder: (context,index){
                        Productreport model = widget.productreports![index];
                        return Card(
                          child: Column(
                            children: [
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(10.0),
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  borderRadius: BorderRadius.only(topLeft: Radius.circular(10.0),
                                  topRight: Radius.circular(10.0)


                                  )
                                ),
                                child: Text(model.categoryname,style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold)),
                              ),
                              Container(
                                padding: EdgeInsets.all(10.0),

                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Text("Name : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                        Text(model.productname,style: TextStyle(fontSize: 14,color: Colors.black),)
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Text("Price : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                        Text("${model.productamount}",style: TextStyle(fontSize: 14,color: Colors.black),)
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Text("Qty : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                        Text("${model.productqty}",style: TextStyle(fontSize: 14,color: Colors.black),)
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Text("Total : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                        Text("${model.totamount}",style: TextStyle(fontSize: 14,color: Colors.black),)
                                      ],
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        );

                  }),
                ),
              ),

              Visibility(
                visible: selectedIndex==1,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.0),
                  width: getWidth(context),
                  child: ListView.builder(
                      itemCount: widget.giftreports!.length,
                      shrinkWrap: true,
                      scrollDirection: Axis.vertical,
                      itemBuilder: (context,index){
                        Giftreport model = widget.giftreports![index];
                        return Card(
                          child: Column(
                            children: [
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(10.0),
                                decoration: BoxDecoration(
                                    color: Colors.blue,
                                    borderRadius: BorderRadius.only(topLeft: Radius.circular(10.0),
                                        topRight: Radius.circular(10.0)


                                    )
                                ),
                                child: Text("Gift",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold)),
                              ),
                              Container(
                                padding: EdgeInsets.all(10.0),

                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Text("Name : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                        Text(model.giftname,style: TextStyle(fontSize: 14,color: Colors.black),)
                                      ],
                                    ),

                                    Row(
                                      children: [
                                        Text("Qty : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                        Text("${model.giftqty}",style: TextStyle(fontSize: 14,color: Colors.black),)
                                      ],
                                    ),

                                  ],
                                ),
                              )
                            ],
                          ),
                        );

                      }),
                ),
              ),
              Visibility(
                visible: selectedIndex==2,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.0),
                  width: getWidth(context),
                  child: ListView.builder(
                      itemCount: widget.samplereports!.length,
                      shrinkWrap: true,
                      scrollDirection: Axis.vertical,
                      itemBuilder: (context,index){
                        Samplereport model = widget.samplereports![index];
                        return Card(
                          child: Column(
                            children: [
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(10.0),
                                decoration: BoxDecoration(
                                    color: Colors.blue,
                                    borderRadius: BorderRadius.only(topLeft: Radius.circular(10.0),
                                        topRight: Radius.circular(10.0)


                                    )
                                ),
                                child: Text("Sample",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold)),
                              ),
                              Container(
                                padding: EdgeInsets.all(10.0),

                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Text("Sample : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                        Text(model.samplename,style: TextStyle(fontSize: 14,color: Colors.black),)
                                      ],
                                    ),

                                    Row(
                                      children: [
                                        Text("Qty : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                        Text("${model.sampleqty}",style: TextStyle(fontSize: 14,color: Colors.black),)
                                      ],
                                    ),

                                  ],
                                ),
                              )
                            ],
                          ),
                        );

                      }),
                ),
              ),

              Visibility(
                visible: companyLevel=="Hardware",
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 5),
                  child: ListView.builder(
                      itemCount: 1,
                      shrinkWrap: true,
                      scrollDirection: Axis.vertical,
                      itemBuilder: (context,index){
                       // Productreport model = widget.productreports![index];
                        return Card(
                          child: Column(
                            children: [
                              Container(

                                width: double.infinity,
                                padding: EdgeInsets.all(10.0),
                                decoration: BoxDecoration(
                                    color: Colors.blue,
                                    borderRadius: BorderRadius.only(topLeft: Radius.circular(10.0),
                                        topRight: Radius.circular(10.0)


                                    )
                                ),
                                child: Text("Shuttering",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold)),
                              ),
                              Container(
                                padding: EdgeInsets.only(left: 10.0,right: 10,top: 10.0),

                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 1,
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              Text("Name : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                              Text("Big",style: TextStyle(fontSize: 14,color: Colors.black),)
                                            ],
                                          ),
                                          vGap(5),
                                          Row(
                                            children: [
                                              Text("Brand : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                              Text("Nawab Gold",style: TextStyle(fontSize: 14,color: Colors.black),)
                                            ],
                                          ),
                                          vGap(5),
                                          Row(
                                            children: [
                                              Text("Color : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                              Text("Red",style: TextStyle(fontSize: 14,color: Colors.black),)
                                            ],
                                          ),
                                          vGap(5),
                                          Row(
                                            children: [
                                              Text("Size : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                              Text("10/12",style: TextStyle(fontSize: 14,color: Colors.black),)
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              Text("Thikness : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                              Text("2 MM",style: TextStyle(fontSize: 14,color: Colors.black),)
                                            ],
                                          ),
                                          vGap(5),
                                          Row(
                                            children: [
                                              Text("Design : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                              Text("A12 MT",style: TextStyle(fontSize: 14,color: Colors.black),)
                                            ],
                                          ),
                                          vGap(5),
                                          Row(
                                            children: [
                                              Text("Rate : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                              Text("10",style: TextStyle(fontSize: 14,color: Colors.black),)
                                            ],
                                          ),
                                          vGap(5),
                                          Row(
                                            children: [
                                              Text("Qty : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                              Text("5",style: TextStyle(fontSize: 14,color: Colors.black),)
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                  padding: EdgeInsets.symmetric(horizontal: 10.0),
                                  child: Divider()),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                child: Row(
                                  children: [
                                    Text("Total : ",style: TextStyle(fontSize: 14,color: Colors.black, fontWeight: FontWeight.bold),),
                                    Text("50",style: TextStyle(fontSize: 14,color: Colors.black),)
                                  ],
                                ),
                              ),
                              vGap(10.0),
                            ],
                          ),
                        );

                      }),
                ),
              )


            ],
          ),
        ),
      ),
    );
  }
}
