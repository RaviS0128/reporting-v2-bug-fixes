import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:reportingplush/modals/AddProductModel/AllGiftValues.dart';
import 'package:reportingplush/modals/AddProductModel/GiftSampleMaster.dart';
import 'package:reportingplush/utils/display_utils.dart';
import 'package:sizer/sizer.dart';

import '../../components/cButton.dart';
import '../../components/common_decoration.dart';
import '../../constants/cColors.dart';
import '../../constants/cStrings.dart';
import '../../modals/AddProductModel/AllSampleValues.dart';
import '../../modals/AddProductModel/CategoryModel.dart';
import '../../modals/AddProductModel/GetSampleMasterResponse.dart';
import '../../modals/AddProductModel/ProductModel.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../utils/local_storage_dart';

class Addproductscreen extends StatefulWidget {
   final String title;
   final GetProductResponse? pharmaProduct;
   final AllGiftValues? allGiftValues;
   final Allsamplevalues? allsamplevalues;

   const Addproductscreen({super.key,required this.title, this.pharmaProduct, this.allGiftValues,this.allsamplevalues});

  @override
  State<Addproductscreen> createState() => _AddproductscreenState();
}

class _AddproductscreenState extends State<Addproductscreen> {

  @override
  Widget build(BuildContext context) {




    return  Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: cblueColor,
        title: Text(
          'Add ${widget.title}',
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
        padding: EdgeInsets.all(10.0),
        child: Column(
          children: [
            Container(),
            widget.title=="Product"?ProductUI(pharmaProduct: widget.pharmaProduct,):Container(),
            widget.title=="Gift"?GiftUI(giftProduct: widget.allGiftValues,):Container(),
            widget.title=="Sample"?SampleUI(sammpleProducts:  widget.allsamplevalues,):Container(),
            // InkWell(
            //   onTap: (){
            //     Navigator.pop(context);
            //   },
            //   child: Container(
            //     child:  Container(
            //       padding: EdgeInsets.symmetric(vertical: 20,horizontal: 20),
            //       decoration: BoxDecoration(
            //         color: cBlueColor,
            //         borderRadius: BorderRadius.circular(10.0),
            //
            //       ),
            //
            //       child: Center(child: Text("Back to DCR",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),)),
            //     ),
            //   ),
            // )
          ],
        ),
      ),
    );
  }
}


// Product Add UI
class ProductUI extends StatefulWidget {
  final GetProductResponse? pharmaProduct;

   const ProductUI({super.key,this.pharmaProduct});

  @override
  State<ProductUI> createState() => _ProductUIState();
}

class _ProductUIState extends State<ProductUI> {
  final RId = Preferences.getRId();
  final companyID = Preferences.getCompanyID();
  String SelectCategory="Select";
  List<String> listCategory = ["category 1","category 1"];
  var headerStyle = TextStyle(color: Colors.black,fontWeight: FontWeight.bold);

  final List<Map<String, dynamic>> data = [

  ];

  bool isFormEdit=false;
  int indexEdit=0;






  bool categoryload =false;
  bool productLoad =false;
  List<ProductCategory> listProductCategoty=[];
  ProductCategory? _productCategory;

  List<AllProduct> listProduct=[];
  AllProduct? _product;
  int index =1;
  TextEditingController mrpController = TextEditingController();
  TextEditingController rateController = TextEditingController();
  TextEditingController quantityController = TextEditingController();
  TextEditingController totalController = TextEditingController();
  GetProductResponse? savedData = GetProductResponse(result: true, message: "", data: []);




  getCategoryMaster() async {
    try {

      setState(() {
        categoryload=true;
      });
      final payload = {

        "companyId": companyID ?? "",
      };

      Response doctorResponse = await Dio().post(
        Endpoints.GET_PRODUCT_CATEGORY,
        data: payload,
      );

      print("getCategoryMaster${doctorResponse.data['result']}");
      print("getCategoryMaster--->${doctorResponse.data.toString()}");

      if (doctorResponse.data['result'] == true) {
        setState(() {
          categoryload=false;
        });

        final categoryResult = GetCategoryResponse.fromJson(doctorResponse.data);
        setState(() {
          listProductCategoty= categoryResult.data;
          print("getCategoryMaster- Length-->${listProductCategoty.length.toString()}");
        });
      }
    } catch (e) {
      setState(() {
        categoryload=false;
      });
      print("getCategoryMaster$e");
    }
  }
  getProductMaster(String categoryid) async {
    try {

      setState(() {
        productLoad=true;
      });
      final payload = {

        "companyId": companyID ?? "",
        "CategoryId": categoryid ?? "",
      };

      Response doctorResponse = await Dio().post(
        Endpoints.GET_PRODUCT_MASTER,
        data: payload,
      );

      print("getProductMaster${doctorResponse.data['result']}");
      print("getProductMaster--->${doctorResponse.data.toString()}");

      if (doctorResponse.data['result'] == true) {
        setState(() {
          productLoad=false;
        });
        final paroductResult = GetProductResponse.fromJson(doctorResponse.data);
        setState(() {
          listProduct= paroductResult.data;
          print("getCategoryMaster- Length-->${listProductCategoty.length.toString()}");
        });

      }
    } catch (e) {
      setState(() {
        productLoad=false;
      });
      print("getProductMaster$e");
    }
  }

  String sendValues = "";

  addData(){

    if(_productCategory==null)
    {
      showErrorMessage(context, "Please select category");
      return;
    }

    if(_product==null)
    {
      showErrorMessage(context, "Please select product");
      return;
    }

    if(rateController.text.isEmpty)
    {
      showErrorMessage(context, "Please enter rate");
      return;
    }
    if(quantityController.text.isEmpty)
    {
      showErrorMessage(context, "Please enter quantity");
      return;
    }

    var categoryid = _productCategory!.categoryId;
    var productId = _product!.productId;
    var rate =  rateController.text.isEmpty?"0":rateController.text;
    var mrp =  mrpController.text.isEmpty?"0":mrpController.text;
    var quanityt =  quantityController.text;
    var total =  (double.parse(quantityController.text)*double.parse(rateController.text.isEmpty?"0":rateController.text)).toString();

    //  String? categoryName;
    //   String? categoryId;
    //   String? quantity;
    //   String? total;

    if(isFormEdit)
      {
        savedData!.data[indexEdit]=  AllProduct(
            productName: _product!.productName,
            productId: _product!.productId,
            mrp: double.parse(mrpController.text),
            rate: double.parse(rateController.text),
            categoryId: _productCategory!.categoryId.toString(),
            categoryName: _productCategory!.category,
            quantity: quanityt.toString(),
            total: total

        );
      }
    else {
      savedData!.data.add(AllProduct(
              productName: _product!.productName,
              productId: _product!.productId,
              mrp: double.parse(mrpController.text),
              rate: double.parse(rateController.text),
              categoryId: _productCategory!.categoryId.toString(),
              categoryName: _productCategory!.category,
              quantity: quanityt.toString(),
              total: total

          ));
    }

    String values = "$categoryid,$productId,$quanityt,$rate,$total";
    savedData!.savedate=values;
    if(isFormEdit)
      {
        data[indexEdit]={
          'Sr.No': index++,
          'Category': _productCategory!.category,
          'Product': _product!.productName,
          'MRP':mrpController.text.isEmpty?"0": mrpController.text,
          'Rate': rateController.text.isEmpty?0:double.parse(rateController.text),
          'Qty': quantityController.text.isEmpty?0:double.parse(quantityController.text),
          'Total':totalController.text.isEmpty?0:double.parse(totalController.text),

        };
      }
    else {
      data.add({
        'Sr.No': index++,
        'Category': _productCategory!.category,
        'Product': _product!.productName,
        'MRP': mrpController.text.isEmpty ? "0" : mrpController.text,
        'Rate': rateController.text.isEmpty ? 0 : double.parse(
            rateController.text),
        'Qty': quantityController.text.isEmpty ? 0 : double.parse(
            quantityController.text),
        'Total': totalController.text.isEmpty ? 0 : double.parse(
            totalController.text),

      });
    }
    if(sendValues=="")
    {
      sendValues = sendValues+values;
    }
    else
    {
      sendValues = "$sendValues|$values";
    }
    print("Send Values $sendValues");

    _productCategory=null;
    _product=null;

    quantityController.clear();
    rateController.clear();
    mrpController.clear();
    totalController.clear();
    quantityController.clear();
      isFormEdit=false;
    setState(() {

    });
  }


  @override
  void initState() {
    getCategoryMaster();
    super.initState();
    setData();
  }

  setData(){
    data.clear();
    if(widget.pharmaProduct!=null)
      {
        for(var x in widget.pharmaProduct!.data)
          {

            var categoryid = x.categoryId;
            var productId = x.productId;
            var rate =  x.rate.toString();
            var mrp =  x.mrp.toString();
            var quanityt =  x.quantity.toString();
          //  var quanityt =  quantityController.text;
            var total =  x.total.toString();
          //  var total =  (double.parse(quantityController.text)*double.parse(rateController.text.isEmpty?"0":rateController.text)).toString();

            savedData!.data.add(
                AllProduct(
                    productName: x.productName,
                    productId: x.productId,
                    mrp: double.parse(mrp),
                    rate: double.parse(rate),
                    categoryId: x.categoryId.toString(),
                    categoryName: x.categoryName,
                    quantity: x.quantity,
                    total: x.total
                ));

            String values = "$categoryid,$productId,$quanityt,$rate,$total";
            savedData!.savedate=values;
            data.add(  {
              'Sr.No': index++,
              'Category': x.categoryName,
              'Product': x.productName,
              'MRP':mrp.toString(),
              'Rate': double.parse(rate),
              'Qty': double.parse(quanityt),
              'Total':double.parse(total),

            });
            if(sendValues=="")
            {
              sendValues = sendValues+values;
            }
            else
            {
              sendValues = "$sendValues|$values";
            }

          }
        setState(() {

        });
      }

  }







  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          color: Colors.white,
          child: Container(
             height: MediaQuery.of(context).size.height*0.78,
            padding: EdgeInsets.all(10.0),
            child: Column(
              children: [
                Column(
                  children: [

                    Row(
                      children: [
                        Expanded(
                          flex:1,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Category:",style:headerStyle ,),

                              Container(
                                color: Colors.white,


                                child: DropdownSearch<String>(
                                  selectedItem:_productCategory==null?"Select Category": _productCategory!.category ?? "Select Category",
                                  items:
                                      (filter, infiniteScrollProps) =>
                                  listProductCategoty
                                      .map((value) => value.category)
                                      .where(
                                        (category) =>
                                    category != null,
                                  )
                                      .cast<String>()
                                      .toList(),

                                  decoratorProps: DropDownDecoratorProps(
                                    decoration: InputDecoration(

                                      contentPadding: EdgeInsets.all(18),

                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: cTextfeildBdrColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                  popupProps: PopupProps.menu(
                                    showSearchBox: true,
                                    searchFieldProps: TextFieldProps(
                                      decoration: InputDecoration(
                                        hintText: "Search ...",
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                          borderSide: BorderSide(
                                            color: cTextfeildBdrColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  onChanged: (v){
                                    var selectValue = listProductCategoty.firstWhere(
                                          (e) => e.category == v,
                                      orElse:
                                          () => ProductCategory(category: '', categoryId: 0),
                                    );

                                    _productCategory=selectValue;
                                    setState(() {

                                    });
                                    getProductMaster(_productCategory!.categoryId.toString());

                                  
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        hGap(10),
                        Expanded(
                          flex:1,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Product:",style:headerStyle ),
                              Container(
                                color: Colors.white,
                                child:  DropdownSearch<String>(
                                  selectedItem:_product==null?"Select Product": _product!.productName ?? "Select Product",
                                  items:
                                      (filter, infiniteScrollProps) =>
                                  listProduct
                                      .map((value) => value.productName)
                                      .where(
                                        (product) =>
                                    product != null,
                                  )
                                      .cast<String>()
                                      .toList(),

                                  decoratorProps: DropDownDecoratorProps(
                                    decoration: InputDecoration(

                                      contentPadding: EdgeInsets.all(18),

                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: cTextfeildBdrColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                  popupProps: PopupProps.menu(
                                    showSearchBox: true,
                                    searchFieldProps: TextFieldProps(
                                      decoration: InputDecoration(
                                        hintText: "Search ...",
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                          borderSide: BorderSide(
                                            color: cTextfeildBdrColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  onChanged: (v){
                                    var selectValue = listProduct.firstWhere(
                                          (e) => e.productName == v,
                                      orElse:
                                          () => AllProduct(productName: '', productId: 0, mrp: null, rate: null),
                                    );

                                    _product=selectValue;
                                    mrpController.text=_product!.mrp.toString();
                                    rateController.text=_product!.rate.toString();

                                    setState(() {

                                    });
                                  
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),

                      ],
                    ),

                    vGap(10),
                    Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child:  Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text("MRP:"),
                          TextFormField(
                            controller:mrpController,
                            keyboardType: TextInputType.number, // Ensures only numbers can be entered
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Filters non-numeric input
                            decoration: CommonDecoration.formDecoration,
                          )
                            ],
                          ),),
                        hGap(10),
                        Expanded(
                          flex: 1,
                          child:  Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text("Rate:"),
                          TextFormField(
                            controller:rateController,
                            keyboardType: TextInputType.number, // Ensures only numbers can be entered
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Filters non-numeric input
                            decoration: CommonDecoration.formDecoration,
                          )
                            ],
                          ),),
                      ],
                    ),
                    vGap(10),
                    Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child:  Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text("Quantity:"),
                          TextFormField(
                            controller:quantityController,
                            onChanged: ((value){
                            //  try{

                                totalController.text=(double.parse(quantityController.text.toString())*double.parse(rateController.text.toString())).toString();
                                setState(() {

                                });
                          //    }
                              // catch(e){
                              //
                              // }
                            }),
                            keyboardType: TextInputType.number, // Ensures only numbers can be entered
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Filters non-numeric input
                            decoration: CommonDecoration.formDecoration,),


                            ],
                          ),),
                        hGap(10),
                        Expanded(
                          flex: 1,
                          child:  Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text("Total:"),
                          TextFormField(
                            controller:totalController,
                            readOnly: true,
                            keyboardType: TextInputType.number, // Ensures only numbers can be entered
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Filters non-numeric input
                            decoration: CommonDecoration.formDecoration,
                          )
                            ],
                          ),),
                        hGap(10),
                        Expanded(
                          flex: 1,
                          child:  Align(
                            alignment: Alignment.bottomCenter,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,

                              children: [
                                Text(""),
                                InkWell(
                                  onTap: (){
                                    addData();
                                  },
                                  child: Container(
                                    height: 50,
                                    width: 100,
                                    padding: EdgeInsets.symmetric(vertical: 10,horizontal: 10),
                                    decoration: BoxDecoration(
                                      color: cBlueColor,
                                      borderRadius: BorderRadius.circular(10.0),

                                    ),

                                    child: Center(child: Text(
                                      isFormEdit?"Update":
                                      "ADD",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),)),
                                  ),
                                ),
                              ],
                            ),
                          ),),
                      ],
                    ),
                  ],
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height*0.35,

                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: Column(
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Table(
                              border: TableBorder.all(),
                              columnWidths: {
                                0:widget.pharmaProduct==null? FixedColumnWidth(40):FixedColumnWidth(150),
                                1: FixedColumnWidth(80),
                                2: FixedColumnWidth(80),
                                3: FixedColumnWidth(80),
                                4: FixedColumnWidth(60),
                                5: FixedColumnWidth(60),
                                6: FixedColumnWidth(80),

                              },
                              children: [
                                _buildHeaderRow(),
                                for(int i=0;i<data.length;i++)
                                _buildDataRow(data[i],i),// for (var item in data)
                                _buildFooterRow(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              ],
            ),
          ),
        ),
        InkWell(
          onTap: (){
          //  Navigator.pop(context,sendValues);
            Navigator.pop(context,savedData);
          },
          child: Container(
            child:  Container(
              padding: EdgeInsets.symmetric(vertical: 20,horizontal: 20),
              decoration: BoxDecoration(
                color: cBlueColor,
                borderRadius: BorderRadius.circular(10.0),

              ),

              child: Center(child: Text("Back to DCR",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),)),
            ),
          ),
        )
      ],
    );
  }
  deleteIndex(index){
    //data.remove(index);
    setState(() {



      print(">>>>>delete $index");
      widget.pharmaProduct!.data.removeAt(index);

      setData();
    });
    Navigator.pop(context);
  }
  
  editIndex(index) async {
    EasyLoading.show();

    indexEdit=index;
    isFormEdit=true;
    
    
    for(var x in listProductCategoty)
      {
        if(widget.pharmaProduct!.data[index].categoryId==x.categoryId.toString())
          {
            _productCategory = x;
          }
      }
    getProductMaster(_productCategory!.categoryId.toString());

   await Future.delayed(Duration(seconds: 2),(){

     for(var x in listProduct)
       {
         if(x.productId==widget.pharmaProduct!.data[index].productId)
           {
             _product =x ;
           }
       }

    });

    mrpController.text=widget.pharmaProduct!.data[index].mrp.toString();
    quantityController.text=widget.pharmaProduct!.data[index].quantity.toString();
    rateController.text=widget.pharmaProduct!.data[index].rate.toString();
    totalController.text=widget.pharmaProduct!.data[index].total.toString();


    setState(() {
      
    });
    EasyLoading.dismiss();
  }

  TableRow _buildHeaderRow() {
    return TableRow(
      decoration: BoxDecoration(color: Colors.grey[300]),
      children: [
        _tableCell("Sr.No", isHeader: true),
        _tableCell("Category", isHeader: true),
        _tableCell("Product", isHeader: true),
        _tableCell("MRP", isHeader: true),
        _tableCell("Rate", isHeader: true),
        _tableCell("Qty", isHeader: true),
        _tableCell("Total", isHeader: true),

      ],
    );
  }

  TableRow _buildDataRow(Map<String, dynamic> item,int index) {
    return TableRow(
      children: [
        widget.pharmaProduct==null?
        _tableCell(item['Sr.No'].toString()):
        Row(
          children: [
           
            IconButton(
              icon: Icon(Icons.edit),
              onPressed: () {
                // Add edit logic here
                editIndex(index);
              },
            ),
            IconButton(
              icon: Icon(Icons.delete),
              onPressed: () {
                print("Deleted>>>>>>>>>>>>>>");
                MyDialog.deleteAlert(context, (){
                  deleteIndex(index);
                });
              },
            ),
            _tableCell(item['Sr.No'].toString()),
          ],
        ),

        _tableCell(item['Category']),
        _tableCell(item['Product']),
        _tableCell(item['MRP']),
        _tableCell(item['Rate'].toString()),
        _tableCell(item['Qty'].toString()),
        _tableCell(item['Total'].toString()),

      ],
    );
  }

  TableRow _buildFooterRow() {
    double totalSum = data.fold<double>(0, (sum, item) => sum + (item['Total'] as double));
    return TableRow(
      decoration: BoxDecoration(color: Colors.grey[200]),
      children: [
        for (int i = 0; i < 5; i++) _tableCell(""),
        _tableCell("Total Sum", isHeader: true),
        _tableCell(totalSum.toString()),
      ],
    );
  }


  Widget _tableCell(String text, {bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
          color: isHeader ? Colors.black : Colors.black87,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}


// Gift Add Ui
class GiftUI extends StatefulWidget {

  AllGiftValues? giftProduct;
   GiftUI({super.key,this.giftProduct});

  @override
  State<GiftUI> createState() => _GiftUIState();
}


class _GiftUIState extends State<GiftUI> {
  int index =1;
  final List<Map<String, dynamic>> data = [];
  AllGiftValues allGiftValues = AllGiftValues();


  var headerStyle = TextStyle(color: Colors.black,fontWeight: FontWeight.bold);
 TextEditingController quantityController = TextEditingController();

  final RId = Preferences.getRId();
  final companyID = Preferences.getCompanyID();
  List<AllGift> listGIt=[];
  AllGift? _gift;
  getGiftMaster() async {
    try {

      setState(() {
        //categoryload=true;
      });
      final payload = {

        "companyId": companyID ?? "",
        "Rid": RId ?? "",
      };

      Response doctorResponse = await Dio().post(
        Endpoints.GET_GIFT_MASTER,
        data: payload,
      );

      print("getCategoryMaster${doctorResponse.data['result']}");
      print("getCategoryMaster--->${doctorResponse.data.toString()}");

      if (doctorResponse.data['result'] == true) {


        final categoryResult = GetGiftMaserResponse.fromJson(doctorResponse.data);
        setState(() {
          listGIt= categoryResult.data;
          print("getCategoryMaster- Length-->${listGIt.length.toString()}");
        });
      }
    } catch (e) {
      setState(() {
        //categoryload=false;
      });
      print("getCategoryMaster$e");
    }
  }

  String sendValues = "";
  bool isFormEdit=false;
  int indexEdit=0;

  addData(){
    if(_gift==null)
    {
      showErrorMessage(context, "Please select gift");
      return;
    }




    if(quantityController.text.isEmpty)
    {
      showErrorMessage(context, "Please enter quantity");
      return;
    }

    var quanityt =  quantityController.text;
    var giftid =  _gift!.giftId;

    String values = "$giftid,$quanityt";

    if(isFormEdit)
      {
       data[indexEdit] ={
          'Sr.No': index++,
    'Gift':_gift!.giftName,
    'Qty': int.parse(quantityController.text)


  };
      }
    else
      {
        data.add(  {
          'Sr.No': index++,
          'Gift':_gift!.giftName,
          'Qty': int.parse(quantityController.text),


        });
      }



    if(isFormEdit)
      {

        allGiftValues.listAllgift[indexEdit]=AllGift(giftName: _gift!.giftName,
            giftId: _gift!.giftId,
            quantitiy: quantityController.text);
      }
    else
      {
        allGiftValues.listAllgift.add(AllGift(giftName: _gift!.giftName,
            giftId: _gift!.giftId,
            quantitiy: quantityController.text));
      }




    if(sendValues=="")
    {
      sendValues = sendValues+values;
    }
    else
    {
      sendValues = "$sendValues|$values";
    }
    allGiftValues.values=sendValues;
    print("Send Values $sendValues");

    _gift=null;

    quantityController.clear();
    isFormEdit=false;
    setState(() {

    });
  }


  @override
  void initState() {
    getGiftMaster();
    super.initState();
    setData();
  }

  setData(){
    data.clear();
    if(widget.giftProduct!=null)
    {
      for(var x in widget.giftProduct!.listAllgift)
      {

        var quanityt =  x.quantitiy;
        var giftid =  x.giftId;
        var name = x.giftName;
        allGiftValues.listAllgift.add(AllGift(giftName: name, giftId: giftid,quantitiy: quanityt));

        String values = "$giftid,$quanityt";

        data.add(  {
          'Sr.No': index++,
          'Gift':name,
          'Qty': int.parse(quanityt.toString()),


        });
        if(sendValues=="")
        {
          sendValues = sendValues+values;
        }
        else
        {
          sendValues = "$sendValues|$values";
        }

      }
      setState(() {

      });
    }

  }


  deleteIndex(index){
    //data.remove(index);
    setState(() {



      print(">>>>>delete $index");
      widget.giftProduct!.listAllgift.removeAt(index);

      setData();
    });
    Navigator.pop(context);
  }

  editIndex(index) async {
    EasyLoading.show();

    indexEdit=index;
    isFormEdit=true;


    for(var x in listGIt)
    {
      if(widget.giftProduct!.listAllgift[index].giftId.toString()==x.giftId.toString())
      {
        _gift = x;
      }
    }



    quantityController.text=widget.giftProduct!.listAllgift[index].quantitiy.toString();


    setState(() {

    });
    EasyLoading.dismiss();
  }


  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Container(
        height: MediaQuery.of(context).size.height*0.78,
        padding: EdgeInsets.all(10.0),
        child: Column(
          children: [
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex:1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Gift:",style:headerStyle ,),

                          Container(
                            color: Colors.white,


                            child:  DropdownSearch<String>(
                              selectedItem:_gift==null?"Select Gift": _gift!.giftName ?? "Select Gifty",
                              items:
                                  (filter, infiniteScrollProps) =>
                              listGIt
                                  .map((value) => value.giftName)
                                  .where(
                                    (category) =>
                                category != null,
                              )
                                  .cast<String>()
                                  .toList(),

                              decoratorProps: DropDownDecoratorProps(
                                decoration: InputDecoration(

                                  contentPadding: EdgeInsets.all(18),

                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: cTextfeildBdrColor,
                                    ),
                                  ),
                                ),
                              ),
                              popupProps: PopupProps.menu(
                                showSearchBox: true,
                                searchFieldProps: TextFieldProps(
                                  decoration: InputDecoration(
                                    hintText: "Search ...",
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: cTextfeildBdrColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              onChanged: (v){
                                var selectValue = listGIt.firstWhere(
                                      (e) => e.giftName == v,
                                  orElse:
                                      () => AllGift(giftName: '', giftId: 0),
                                );

                                _gift=selectValue;
                                setState(() {

                                });


                              
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    hGap(10),
                    Expanded(
                      flex: 1,
                      child:  Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text("Quantity:"),
                          TextFormField(
                            controller:quantityController,
                            keyboardType: TextInputType.number, // Ensures only numbers can be entered
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Filters non-numeric input
                            decoration: CommonDecoration.formDecoration,

                          )
                        ],
                      ),),
                  ],
                ),

                vGap(10),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child:Container(),),
                    hGap(10),
                    Expanded(
                      flex: 1,
                      child:  Align(
                        alignment: Alignment.bottomCenter,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,

                          children: [
                            Text(""),
                            InkWell(
                              onTap: (){
                                addData();
                              },
                              child: Container(
                                height: 50,
                                width: 100,
                                padding: EdgeInsets.symmetric(vertical: 10,horizontal: 10),
                                decoration: BoxDecoration(
                                  color: cBlueColor,
                                  borderRadius: BorderRadius.circular(10.0),

                                ),

                                child: Center(child: Text("ADD",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),)),
                              ),
                            ),
                          ],
                        ),
                      ),),
                  ],
                ),
              ],
            ),
            SizedBox(
              height: MediaQuery.of(context).size.height*0.4,

              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Table(
                          border: TableBorder.all(),
                          columnWidths: {
                            0:widget.giftProduct==null? FixedColumnWidth(40):FixedColumnWidth(150),
                            1: FixedColumnWidth(150),
                            2: FixedColumnWidth(100),

                          },
                          children: [
                            _buildHeaderRow(),
                            for(int i=0;i<data.length;i++)_buildDataRow(data[i],i),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            InkWell(
              onTap: (){
                Navigator.pop(context,allGiftValues);
              },
              child: Container(
                child:  Container(
                  padding: EdgeInsets.symmetric(vertical: 20,horizontal: 20),
                  decoration: BoxDecoration(
                    color: cBlueColor,
                    borderRadius: BorderRadius.circular(10.0),

                  ),

                  child: Center(child: Text("Back to DCR",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),)),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  TableRow _buildHeaderRow() {
    return TableRow(
      decoration: BoxDecoration(color: Colors.grey[300]),
      children: [
        _tableCell("Sr.No", isHeader: true),
        _tableCell("Gift", isHeader: true),
        _tableCell("Qty", isHeader: true),

      ],
    );
  }

  //  'Sr.No': 1,
  //       'Gift': 'Electronics',
  //       'Qty': 2,

  TableRow _buildDataRow(Map<String, dynamic> item, int index) {
    return TableRow(
      children: [
        widget.giftProduct==null?
        _tableCell(item['Sr.No'].toString()):
        Row(
          children: [

            IconButton(
              icon: Icon(Icons.edit),
              onPressed: () {
                // Add edit logic here
                editIndex(index);
              },
            ),
            IconButton(
              icon: Icon(Icons.delete),
              onPressed: () {
                print("Deleted>>>>>>>>>>>>>>");
                MyDialog.deleteAlert(context, (){
                  deleteIndex(index);
                });
              },
            ),
            _tableCell(item['Sr.No'].toString()),
          ],
        ),
        _tableCell(item['Gift']),
        _tableCell(item['Qty'].toString()),
      ],
    );
  }

  TableRow _buildFooterRow() {
    int totalSum = data.fold<int>(0, (sum, item) => sum + (item['Total'] as int));
    return TableRow(
      decoration: BoxDecoration(color: Colors.grey[200]),
      children: [
        for (int i = 0; i < 8; i++) _tableCell(""),
        _tableCell("Total Sum", isHeader: true),
        _tableCell(totalSum.toString()),
      ],
    );
  }


  Widget _tableCell(String text, {bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
          color: isHeader ? Colors.black : Colors.black87,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}



//SampleUI
class SampleUI extends StatefulWidget {
  Allsamplevalues? sammpleProducts;
  SampleUI({super.key, this.sammpleProducts});

  @override
  State<SampleUI> createState() => _SampleUIState();
}

class _SampleUIState extends State<SampleUI>  {
  Allsamplevalues allSampleValues = Allsamplevalues();
  final List<Map<String, dynamic>> data = [];
  String SelectCategory="Select";
  List<String> listCategory = ["Gift 1","Gift 1"];
  var headerStyle = TextStyle(color: Colors.black,fontWeight: FontWeight.bold);
  TextEditingController quantityController = TextEditingController();
  bool isFormEdit=false;
  int indexEdit=0;
  final RId = Preferences.getRId();
  final companyID = Preferences.getCompanyID();

  List<AllSample> listSample=[];
  AllSample? _sample;
  int index=1;

  List<ProductCategory> listProductCategoty=[];
  ProductCategory? _productCategory;
  getCategoryMaster() async {
    try {


      final payload = {

        "companyId": companyID ?? "",
      };

      Response doctorResponse = await Dio().post(
        Endpoints.GET_PRODUCT_CATEGORY,
        data: payload,
      );

      print("getCategoryMaster${doctorResponse.data['result']}");
      print("getCategoryMaster--->${doctorResponse.data.toString()}");

      if (doctorResponse.data['result'] == true) {
        setState(() {
        });

        final categoryResult = GetCategoryResponse.fromJson(doctorResponse.data);
        setState(() {
          listProductCategoty= categoryResult.data;
          print("getCategoryMaster- Length-->${listProductCategoty.length.toString()}");
        });
      }
    } catch (e) {
      setState(() {
      });
      print("getCategoryMaster$e");
    }
  }

  getSampleMaster(var productCategory) async {
    EasyLoading.show();
    try {



      final payload = {

        "companyId": companyID ?? "",
        "categoryId": productCategory ?? "",
        "Rid": RId ?? "",
      };

      Response doctorResponse = await Dio().post(
        Endpoints.GET_SAMPLE_MASTER,
        data: payload,
      );

      print("getCategoryMaster${doctorResponse.data['result']}");
      print("getCategoryMaster--->${doctorResponse.data.toString()}");

      if (doctorResponse.data['result'] == true) {
        setState(() {
        });

        final sampleResult = GetSampleMasterResponse.fromJson(doctorResponse.data);
        setState(() {
          listSample= sampleResult.data;
          print("getCategoryMaster- Length-->${listProductCategoty.length.toString()}");
        });
      }
      EasyLoading.dismiss();
    } catch (e) {
      EasyLoading.dismiss();
      setState(() {
      });
      print("getCategoryMaster$e");
    }
  }

  String sendValues = "";

  addData(){

    if(_productCategory==null)
    {
      showErrorMessage(context, "Please select category");
      return;
    }

    if(_sample==null)
    {
      showErrorMessage(context, "Please select sample");
      return;
    }




    if(quantityController.text.isEmpty)
    {
      showErrorMessage(context, "Please enter quantity");
      return;
    }

    var quanityt =  quantityController.text;
    var sample =  _sample!.sampleId;
    var category = _productCategory!.categoryId;

    String values = "$category,$sample,$quanityt";


    if(isFormEdit)
      {
      data[indexEdit]=  {
           'Sr.No': index++,
         'Category': _productCategory!.category,
        'Sample': _sample!.sampleName,
         'Qty': int.parse(quantityController.text)
      };
      }
     else
       {
         data.add(  {
           'Sr.No': index++,
           'Category': _productCategory!.category,
           'Sample': _sample!.sampleName,
           'Qty': int.parse(quantityController.text)
         });
       }



     if(isFormEdit)
       {
         allSampleValues.listAllSample[indexEdit]=AllSample(sampleName: _sample!.sampleName,
             sampleId: _sample!.sampleId,quanity: quantityController.text,
             category: _productCategory!.category,categoryID: _productCategory!.categoryId.toString());
       }
     else
       {
         allSampleValues.listAllSample.add(AllSample(sampleName: _sample!.sampleName,
             sampleId: _sample!.sampleId,quanity: quantityController.text,category: _productCategory!.category,categoryID: _productCategory!.categoryId.toString()));
       }




    if(sendValues=="")
    {
      sendValues = sendValues+values;
    }
    else
    {
      sendValues = "$sendValues|$values";
    }
    allSampleValues.values = sendValues;
    print("Send Values $sendValues");

    _sample=null;
    _productCategory=null;

    quantityController.clear();
    isFormEdit=false;
    setState(() {

    });
  }


  @override
  void initState() {
    getCategoryMaster();
    setData();
    super.initState();
  }


  setData(){
    data.clear();
    if(widget.sammpleProducts!=null)
    {
      for(var x in widget.sammpleProducts!.listAllSample)
      {

        var quanityt =  x.quanity;
        var sampleid =  x.sampleId;
        var name = x.sampleName;
        var category = x.category;
        var cateoryID = x.categoryID;
        allSampleValues.listAllSample.add(AllSample(sampleName: name, sampleId: sampleid,quanity: quanityt));

        String values = "$cateoryID,$sampleid,$quanityt";

        data.add(  {
          'Sr.No': index++,
          'Category': category,
          'Sample': name,
          'Qty': int.parse(quanityt.toString())


        });
        if(sendValues=="")
        {
          sendValues = sendValues+values;
        }
        else
        {
          sendValues = "$sendValues|$values";
        }

      }
      setState(() {

      });
    }

  }


  deleteIndex(index){
    //data.remove(index);
    setState(() {



      print(">>>>>delete $index");
      widget.sammpleProducts!.listAllSample.removeAt(index);

      setData();
    });
    Navigator.pop(context);
  }

  editIndex(index) async {
    EasyLoading.show();

    indexEdit=index;
    isFormEdit=true;


    for(var x in listProductCategoty)
    {
      log("listProductCategoty  >> ${x.categoryId} ${(widget.sammpleProducts!.listAllSample[indexEdit].categoryID)}");
      if(widget.sammpleProducts!.listAllSample[indexEdit].categoryID.toString()==x.categoryId.toString())
      {
        _productCategory = x;

        await getSampleMaster(_productCategory!.categoryId.toString());
      }
    }
    Future.delayed(Duration(seconds: 3),(){
      for(var x in listSample)
      {
        log("listSample  >> ${x.sampleId} ${widget.sammpleProducts!.listAllSample[indexEdit].sampleId.toString()==x.sampleId.toString()}");
        if(widget.sammpleProducts!.listAllSample[indexEdit].sampleId.toString()==x.sampleId.toString())
        {
          _sample=x;
          setState(() {

          });
        }
      }
    });




    quantityController.text=widget.sammpleProducts!.listAllSample[index].quanity.toString();


    setState(() {

    });
    EasyLoading.dismiss();
  }


  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Container(
        height: MediaQuery.of(context).size.height*0.8,
        padding: EdgeInsets.all(10.0),
        child: Column(
          children: [
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex:1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Category:",style:headerStyle ,),

                          Container(
                            color: Colors.white,


                            child: DropdownSearch<String>(
                              selectedItem:_productCategory==null?"Select Category": _productCategory!.category ?? "Select Category",
                              items:
                                  (filter, infiniteScrollProps) =>
                              listProductCategoty
                                  .map((value) => value.category)
                                  .where(
                                    (category) =>
                                category != null,
                              )
                                  .cast<String>()
                                  .toList(),

                              decoratorProps: DropDownDecoratorProps(
                                decoration: InputDecoration(

                                  contentPadding: EdgeInsets.all(18),

                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: cTextfeildBdrColor,
                                    ),
                                  ),
                                ),
                              ),
                              popupProps: PopupProps.menu(
                                showSearchBox: true,
                                searchFieldProps: TextFieldProps(
                                  decoration: InputDecoration(
                                    hintText: "Search ...",
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: cTextfeildBdrColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              onChanged: (v){
                                var selectValue = listProductCategoty.firstWhere(
                                      (e) => e.category == v,
                                  orElse:
                                      () => ProductCategory(category: '', categoryId: 0),
                                );

                                _productCategory=selectValue;
                                getSampleMaster(_productCategory!.categoryId.toString());
                                setState(() {

                                });

                              
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                vGap(10),
                Row(
                  children: [
                    Expanded(
                      flex:1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("SampleF:",style:headerStyle ,),

                          Container(
                            color: Colors.white,


                            child:  DropdownSearch<String>(
                              selectedItem:_sample==null?"Select Sample": _sample!.sampleName ?? "Select Sample",
                              items:
                                  (filter, infiniteScrollProps) =>
                              listSample
                                  .map((value) => value.sampleName)
                                  .where(
                                    (category) =>
                                category != null,
                              )
                                  .cast<String>()
                                  .toList(),

                              decoratorProps: DropDownDecoratorProps(
                                decoration: InputDecoration(

                                  contentPadding: EdgeInsets.all(18),

                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: cTextfeildBdrColor,
                                    ),
                                  ),
                                ),
                              ),
                              popupProps: PopupProps.menu(
                                showSearchBox: true,
                                searchFieldProps: TextFieldProps(
                                  decoration: InputDecoration(
                                    hintText: "Search ...",
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: cTextfeildBdrColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              onChanged: (v){
                                var selectValue = listSample.firstWhere(
                                      (e) => e.sampleName == v,
                                  orElse:
                                      () => AllSample(sampleName: '', sampleId: 0),
                                );

                              _sample=selectValue;
                                setState(() {

                                });

                              
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    hGap(10),
                    Expanded(
                      flex: 1,
                      child:  Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text("Quantity:"),
                          TextFormField(
                            controller:quantityController,
                            keyboardType: TextInputType.number, // Ensures only numbers can be entered
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Filters non-numeric input
                            decoration: CommonDecoration.formDecoration,

                          )
                        ],
                      ),),
                  ],
                ),

                vGap(10),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child:Container(),),
                    hGap(10),
                    Expanded(
                      flex: 1,
                      child:  Align(
                        alignment: Alignment.bottomCenter,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,

                          children: [
                            Text(""),
                            InkWell(
                              onTap: (){
                                addData();
                              },
                              child: Container(
                                height: 50,
                                width: 100,
                                padding: EdgeInsets.symmetric(vertical: 10,horizontal: 10),
                                decoration: BoxDecoration(
                                  color: cBlueColor,
                                  borderRadius: BorderRadius.circular(10.0),

                                ),

                                child: Center(child: Text(isFormEdit?"Update":"ADD",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),)),
                              ),
                            ),
                          ],
                        ),
                      ),),
                  ],
                ),
              ],
            ),
            SizedBox(
              height: MediaQuery.of(context).size.height*0.35,

              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Table(
                          border: TableBorder.all(),
                          columnWidths: {
                            0:widget.sammpleProducts==null? FixedColumnWidth(40):FixedColumnWidth(150),
                            1: FixedColumnWidth(80),
                            2: FixedColumnWidth(80),
                            3: FixedColumnWidth(80),

                          },
                          children: [
                            _buildHeaderRow(),
                            for(int i=0;i<data.length;i++)_buildDataRow(data[i],i),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            InkWell(
              onTap: (){
                Navigator.pop(context,allSampleValues);
              },
              child: Container(
                child:  Container(
                  padding: EdgeInsets.symmetric(vertical: 20,horizontal: 20),
                  decoration: BoxDecoration(
                    color: cBlueColor,
                    borderRadius: BorderRadius.circular(10.0),

                  ),

                  child: Center(child: Text("Back to DCR",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),)),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }


  // 'Sr.No': 1,
  //       'Category': 'Electronics',
  //       'Sample': 'Laptop',
  //       'Qty': 2,
  TableRow _buildHeaderRow() {
    return TableRow(
      decoration: BoxDecoration(color: Colors.grey[300]),
      children: [
        _tableCell("Sr.No", isHeader: true),
        _tableCell("Category", isHeader: true),
        _tableCell("Sample", isHeader: true),
        _tableCell("Qty", isHeader: true),

      ],
    );
  }

  TableRow _buildDataRow(Map<String, dynamic> item,int index) {
    return TableRow(
      children: [
        widget.sammpleProducts==null?
        _tableCell(item['Sr.No'].toString()):
        Row(
          children: [

            IconButton(
              icon: Icon(Icons.edit),
              onPressed: () {
                // Add edit logic here
                editIndex(index);
              },
            ),
            IconButton(
              icon: Icon(Icons.delete),
              onPressed: () {
                print("Deleted>>>>>>>>>>>>>>");
                MyDialog.deleteAlert(context, (){
                  deleteIndex(index);
                });
              },
            ),
            _tableCell(item['Sr.No'].toString()),
          ],
        ),
        _tableCell(item['Category']),
        _tableCell(item['Sample']),
        _tableCell(item['Qty'].toString()),

      ],
    );
  }



  Widget _tableCell(String text, {bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
          color: isHeader ? Colors.black : Colors.black87,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}


class MyDialog{
  static deleteAlert(BuildContext context,Function click) {
    return
      showDialog(
          useSafeArea: true,
          barrierDismissible: false,
          context: context,
          builder: (context) => Center(
            child:AlertDialog(
                insetPadding: EdgeInsets.all(15),
                buttonPadding: EdgeInsets.all(15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10.0))),
                title: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        "Delete",
                        style: TextStyles.getHeadline28(
                            fontSize: 20, textColor: cBlackColor),
                      ),
                    ),
                    vGap(15),
                    Text(
                      "Are you sure want to delete?",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                    ),
                    vGap(20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        vGap(2.h),
                        CButton(
                            border: Border.all(color: cblueColor),
                            height: 40,
                            width: getWidth(context) / 4,
                            color: cWhiteColor,
                            borderRadius: 25,
                            text: Text(
                              CStrings.cancel,
                              style: TextStyle(
                                  color: cblueColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.normal),
                            ),
                            onPressed: () async {
                              Navigator.pop(context);
                            }),
                        hGap(10),
                        CButton(
                          border: Border.all(color: cblueColor),
                          color: cWhiteColor,
                          height: 40,
                          width: getWidth(context) / 4,
                          borderRadius: 25,
                          text: Text(
                            CStrings.ok,
                            style: TextStyle(
                                color: cblueColor,
                                fontSize: 15,
                                fontWeight: FontWeight.normal),
                          ),
                          onPressed: () async {
                            click();
                          },
                        ),
                      ],
                    ),
                  ],
                )),
          ));


  }

}


