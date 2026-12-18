
import 'package:dio/dio.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:reportingplush/modals/AddProductModel/BrandModel.dart';
import 'package:reportingplush/modals/AddProductModel/ColorModel.dart';
import 'package:reportingplush/modals/AddProductModel/DesignCodeModel.dart';
import 'package:reportingplush/modals/AddProductModel/GetThiknessModel.dart';
import 'package:reportingplush/modals/AddProductModel/SizeModel.dart';

import '../../components/common_decoration.dart';
import '../../constants/cColors.dart';
import '../../modals/AddProductModel/CategoryModel.dart';
import '../../modals/AddProductModel/ProductModel.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';
import '../AddProductScreen/AddProductScreen.dart';

class ProductOrderScreen extends StatefulWidget {
   AllHardware? allHardware;
   ProductOrderScreen({super.key,this.allHardware});

  @override
  State<ProductOrderScreen> createState() => _ProductOrderScreenState();
}

class _ProductOrderScreenState extends State<ProductOrderScreen>
{
  final List<Map<String, dynamic>> data = [


  ];


  final RId = Preferences.getRId();
  final companyID = Preferences.getCompanyID();
  String SelectCategory="Select";
  List<String> listCategory = ["category 1","category 1"];

  bool isFormEdit=false;
  int indexEdit=0;
  var headerStyle = TextStyle(color: Colors.black,fontWeight: FontWeight.bold);

  bool categoryload =false;
  bool productLoad =false;
  List<ProductCategory> listProductCategoty=[];
  ProductCategory? _productCategory;

  List<AllProduct> listProduct=[];
  AllProduct? _product;


  List<AllBrand> listBrand=[];
  AllBrand? _brand;



  List<AllColor> listColor=[];
  AllColor? _color;

  List<AllSize> listSize=[];
  AllSize? _size;
  int index=1;
  List<AllDesgnCode> listDesignCode=[];
  AllDesgnCode? _desgnCode;
  List<AllThikness> listThikness=[];
  AllThikness? _thikness;
  TextEditingController rateControlller = TextEditingController();
  TextEditingController quantityController = TextEditingController();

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
 Future<void> getProductMaster(String categoryid) async {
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


  getBrandMaster(String categoryid) async {
    try {

      setState(() {
        productLoad=true;
      });
      final payload = {

        "companyId": companyID ?? "",
        "CategoryId": categoryid ?? "",
      };

      Response doctorResponse = await Dio().post(
        Endpoints.GET_BRAND_MASTER,
        data: payload,
      );

      print("getBrandMaster${doctorResponse.data['result']}");
      print("getBrandMaster--->${doctorResponse.data.toString()}");

      if (doctorResponse.data['result'] == true) {
        setState(() {
          productLoad=false;
        });
        final paroductResult = GetBrandResponse.fromJson(doctorResponse.data);
        setState(() {
          listBrand= paroductResult.data;
          print("getCategoryMaster- Length-->${listBrand.length.toString()}");
        });

      }
    } catch (e) {
      setState(() {
        productLoad=false;
      });
      print("getBrandMaster$e");
    }
  }



  getColorMaster(String categoryid) async {
    try {

      setState(() {
        productLoad=true;
      });
      final payload = {

        "companyId": companyID ?? "",
        "CategoryId": categoryid ?? "",
      };

      Response doctorResponse = await Dio().post(
        Endpoints.GET_COLOR_MASTER,
        data: payload,
      );

      print("getColorMaster${doctorResponse.data['result']}");
      print("getColorMaster--->${doctorResponse.data.toString()}");

      if (doctorResponse.data['result'] == true) {
        setState(() {
          productLoad=false;
        });
        final paroductResult = GetColorResponse.fromJson(doctorResponse.data);
        setState(() {
          listColor= paroductResult.data;
          print("getColorMaster- Length-->${listProductCategoty.length.toString()}");
        });

      }
    } catch (e) {
      setState(() {
        productLoad=false;
      });
      print("getColorMaster$e");
    }
  }
  getSizeMaster(String categoryid) async {
    try {

      setState(() {
        productLoad=true;
      });
      final payload = {

        "companyId": companyID ?? "",
        "CategoryId": categoryid ?? "",
      };

      Response doctorResponse = await Dio().post(
        Endpoints.GET_SIZE_MASTER,
        data: payload,
      );

      print("getSizeMaster${doctorResponse.data['result']}");
      print("getSizeMaster--->${doctorResponse.data.toString()}");

      if (doctorResponse.data['result'] == true) {
        setState(() {
          productLoad=false;
        });
        final paroductResult = GetSizeResponse.fromJson(doctorResponse.data);
        setState(() {
          listSize= paroductResult.data;
          print("getSizeMaster- Length-->${listProductCategoty.length.toString()}");
        });

      }
    } catch (e) {
      setState(() {
        productLoad=false;
      });
      print("getSizeMaster$e");
    }
  }
  getDesignCodeMAster(String categoryid) async {
    try {

      setState(() {
        productLoad=true;
      });
      final payload = {

        "companyId": companyID ?? "",
        "CategoryId": categoryid ?? "",
      };

      Response doctorResponse = await Dio().post(
        Endpoints.GET_DESIGN_CODE_MASTER,
        data: payload,
      );

      print("getSizeMaster${doctorResponse.data['result']}");
      print("getSizeMaster--->${doctorResponse.data.toString()}");

      if (doctorResponse.data['result'] == true) {
        setState(() {
          productLoad=false;
        });
        final paroductResult = GetDesignCodeResponse.fromJson(doctorResponse.data);
        setState(() {
          listDesignCode= paroductResult.data;
          print("getSizeMaster- Length-->${listProductCategoty.length.toString()}");
        });

      }
    } catch (e) {
      setState(() {
        productLoad=false;
      });
      print("getSizeMaster$e");
    }
  }
  getThiknessMaster(String categoryid) async {
    try {

      setState(() {
        productLoad=true;
      });
      final payload = {

        "companyId": companyID ?? "",
        "CategoryId": categoryid ?? "",
      };

      Response doctorResponse = await Dio().post(
        Endpoints.GET_THIKNESS_MASTER,
        data: payload,
      );

      print("getThiknessMaster${doctorResponse.data['result']}");
      print("getThiknessMaster--->${doctorResponse.data.toString()}");

      if (doctorResponse.data['result'] == true) {
        setState(() {
          productLoad=false;
        });
        final paroductResult = GetThiknessResponse.fromJson(doctorResponse.data);
        setState(() {
          listThikness= paroductResult.data;
          print("getThiknessMaster- Length-->${listProductCategoty.length.toString()}");
        });

      }
    } catch (e) {
      setState(() {
        productLoad=false;
      });
      print("getThiknessMaster$e");
    }
  }
  String sendValues = "";
  AllHardware allHardware = AllHardware();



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

    if(quantityController.text.isEmpty)
    {
      showErrorMessage(context, "Please enter quantity");
      return;
    }

    var categoryid = _productCategory!.categoryId;
    var productId = _product!.productId;
    var brand = _brand==null?"0":_brand!.brandId;
    var color = _color==null?"0":_color!.colorId;
    var size = _size==null?"0":_size!.sizeId;
    var designcode = _desgnCode==null?"0":_desgnCode!.designCodeId;
    var thikness = _thikness==null?"0":_thikness!.thiknessId;
    var rate =  rateControlller.text.isEmpty?"0":rateControlller.text;
    var quanityt =  quantityController.text;
    var total =  (int.parse(quantityController.text)*int.parse(rateControlller.text.isEmpty?"0":rateControlller.text)).toString();


    // //catid,pid,brandid,colorid,designcodeid,sizeid,thiknessid,pqty,paamount,totamount
    String values = "$categoryid,$productId,$brand,$designcode,$color,$size,$thikness,$quanityt,$rate,$total";



    setState(() {

      if(sendValues=="")
        {
          sendValues = sendValues+values;
        }
      else
        {
          sendValues = "$sendValues|$values";
        }
      print("Send Values $sendValues");
      if(isFormEdit)
        {
          data[indexEdit]={
            'Sr.No': index++,
            'Category': _productCategory!.category,
            'Product': _product!.productName,
            'Brand':_brand==null?"--": _brand!.brandName,
            'Color': _color==null?"--":_color!.colorName,
            'Design': _desgnCode==null?"--":_desgnCode!.designCodeName,
            'Size': _size==null?"--":_size!.sizeName,
            'Thickness': _thikness==null?"--":_thikness!.thiknessName,
            'Qty': int.parse(quantityController.text),
            'Rate': rateControlller.text.isEmpty?0:int.parse(rateControlller.text),
            'Total': int.parse(quantityController.text)*int.parse(rateControlller.text.isEmpty?"0":rateControlller.text)
          };
        }
       else
         {
           data.add({
             'Sr.No': index++,
             'Category': _productCategory!.category,
             'Product': _product!.productName,
             'Brand':_brand==null?"--": _brand!.brandName,
             'Color': _color==null?"--":_color!.colorName,
             'Design': _desgnCode==null?"--":_desgnCode!.designCodeName,
             'Size': _size==null?"--":_size!.sizeName,
             'Thickness': _thikness==null?"--":_thikness!.thiknessName,
             'Qty': int.parse(quantityController.text),
             'Rate': rateControlller.text.isEmpty?0:int.parse(rateControlller.text),
             'Total': int.parse(quantityController.text)*int.parse(rateControlller.text.isEmpty?"0":rateControlller.text)
           });
         }




      if(isFormEdit)
        {
         allHardware.data[indexEdit]= HardwareModel(
              productCategory: _productCategory,
              allProduct: _product,
              allBrand: _brand,
              allColor: _color,
              allSize: _size,
              allDesgnCode: _desgnCode,
              thiknes:_thikness,
              rate: rateControlller.text,
              quanitity: quantityController.text,
              total: (int.parse(quantityController.text)*int.parse(rateControlller.text.isEmpty?"0":rateControlller.text)).toString()
          );
        }
      else
        {

          allHardware.data.add(HardwareModel(
              productCategory: _productCategory,
              allProduct: _product,
              allBrand: _brand,
              allColor: _color,
              allSize: _size,
              allDesgnCode: _desgnCode,
              thiknes: _thikness,
              rate: rateControlller.text,
              quanitity: quantityController.text,
              total: (int.parse(quantityController.text)*int.parse(rateControlller.text.isEmpty?"0":rateControlller.text)).toString()
          ));
        }


      allHardware.sendValues=sendValues;


      _productCategory=null;
      _product=null;
      _brand=null;
      _color=null;
      _size=null;
      _desgnCode=null;
       quantityController.clear();
       rateControlller.clear();
      isFormEdit=false;
    });




  }

  @override
  void initState() {
    getCategoryMaster();
    setData();

    super.initState();
  }
  setData(){
    setState(() {
      data.clear();
      if(widget.allHardware!=null)
        {
          for(var x in widget.allHardware!.data)
            {
              setState(() {


                print("Send Values $sendValues");
                data.add({
                  'Sr.No': index++,
                  'Category': x.productCategory!.category,
                  'Product': x.allProduct!.productName,
                  'Brand':x.allBrand==null?"--": x.allBrand!.brandName,
                  'Color': x.allColor==null?"--":x.allColor!.colorName,
                  'Design': x.allDesgnCode==null?"--":x.allDesgnCode!.designCodeName,
                  'Size': x.allSize==null?"--":x.allSize!.sizeName,
                  'Thickness':  x.thiknes==null?"--":x.thiknes!.thiknessName,
                  'Qty': int.parse(x.quanitity.toString()),
                  'Rate': int.parse(x.total.toString()),
                  'Total': int.parse(x.quanitity.toString())*int.parse(x.total.toString())
                });

                allHardware.data.add(HardwareModel(
                    productCategory: x.productCategory,
                    allProduct: x.allProduct,
                    allBrand: x.allBrand,
                    allColor: x.allColor,
                    allSize: x.allSize,
                    allDesgnCode: x.allDesgnCode,
                    thiknes: x.thiknes,
                    rate: x.rate.toString(),
                    quanitity: x.quanitity.toString(),
                    total:(int.parse(x.quanitity.toString())*int.parse(x.total.toString())).toString(),
                ));
                allHardware.sendValues=sendValues;


              });
            }
        }
    });



  }
  deleteIndex(index){
    //data.remove(index);
    setState(() {



      print(">>>>>delete $index");
      widget.allHardware!.data.removeAt(index);

      setData();
    });
    Navigator.pop(context);
  }

  editIndex(index) async {
    EasyLoading.show();

    indexEdit=index;
    isFormEdit=true;

    print("ALLLLLL $listProductCategoty");


    for(var x in listProductCategoty)
    {
      print("ALLLLLL ${widget.allHardware!.data[index].productCategory!.categoryId}");
      print("ALLLLLL ${widget.allHardware!.data[index].productCategory!.categoryId}");
      if(widget.allHardware!.data[index].productCategory!.categoryId.toString()==x.categoryId.toString())
      {

        print("ALLLLLL Match");
        _productCategory = x;
      }
    }
    await Future.delayed(Duration(seconds: 2),(){
      // getProductMaster(_productCategory!.categoryId.toString());
      // getBrandMaster(_productCategory!.categoryId.toString());
      // getColorMaster(_productCategory!.categoryId.toString());
      // getSizeMaster(_productCategory!.categoryId.toString());
      // getDesignCodeMAster(_productCategory!.categoryId.toString());
      fetchAllData(false);

    });


    await Future.delayed(Duration(seconds: 5),(){

      for(var x in listProduct) {
        if(x.productId==widget.allHardware!.data[index].allProduct!.productId)
        {
          _product =x ;
        }
      }
      for(var x in listBrand) {
        if(x.brandId==widget.allHardware!.data[index].allBrand!.brandId)
        {
          _brand =x ;
        }
      }
      for(var x in listColor) {
        if(x.colorId==widget.allHardware!.data[index].allColor!.colorId)
        {
          _color =x ;
        }
      }
      for(var x in listSize) {
        if(x.sizeId==widget.allHardware!.data[index].allSize!.sizeId)
        {
          _size =x ;
        }
      }
      for(var x in listDesignCode) {
        if(x.designCodeId==widget.allHardware!.data[index].allDesgnCode!.designCodeId)
        {
          _desgnCode =x ;
        }
      }


      for(var x in listThikness) {
        if(x.thiknessId==widget.allHardware!.data[index].thiknes!.thiknessId)
        {
          _thikness =x ;
        }
      }

    });

    quantityController.text=widget.allHardware!.data[index].quanitity.toString();
    rateControlller.text=widget.allHardware!.data[index].rate.toString();
    // .text=widget.pharmaProduct!.data[index].total.toString();


    setState(() {

    });
    EasyLoading.dismiss();

  }

  Future<void> fetchAllData(bool isloader) async {

    if(isloader)
      {
        EasyLoading.show();
      }

    await Future.wait(<Future>[
      getProductMaster(_productCategory!.categoryId.toString()),
      getBrandMaster(_productCategory!.categoryId.toString()),
      getColorMaster(_productCategory!.categoryId.toString()),
      getSizeMaster(_productCategory!.categoryId.toString()),
      getDesignCodeMAster(_productCategory!.categoryId.toString()),
      getThiknessMaster(_productCategory!.categoryId.toString()),
    ]);

    if(isloader)
      {
        EasyLoading.dismiss();
      }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: cblueColor,
        title: Text(
          'Add Product Order',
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
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Column(
          children: [
            Container(
            padding: EdgeInsets.all(10.0),
            child: Column(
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

                                fetchAllData(true);

                                // getProductMaster(_productCategory!.categoryId.toString());
                                // getBrandMaster(_productCategory!.categoryId.toString());
                                // getColorMaster(_productCategory!.categoryId.toString());
                                // getSizeMaster(_productCategory!.categoryId.toString());
                                // getDesignCodeMAster(_productCategory!.categoryId.toString());
                              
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
                vGap(5),
                Row(
                  children: [
                    Expanded(
                      flex:1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text("Brand:",style:headerStyle ),
                          Container(
                            color: Colors.white,


                            child:  DropdownSearch<String>(
                              selectedItem:_brand==null?"Select Brand": _brand!.brandName ?? "Select Brand",
                              items:
                                  (filter, infiniteScrollProps) =>
                              listBrand
                                  .map((value) => value.brandName)
                                  .where(
                                    (brand) =>
                                    brand != null,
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
                                var selectValue = listBrand.firstWhere(
                                      (e) => e.brandName == v,
                                  orElse:
                                      () => AllBrand(brandName: '', brandId: 0),
                                );

                                _brand=selectValue;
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
                          Text("Color:",style:headerStyle ),
                          Container(
                            color: Colors.white,
                            child: DropdownSearch<String>(
                              selectedItem:_color==null?"Select Color": _color!.colorName ?? "Select Color",
                              items:
                                  (filter, infiniteScrollProps) =>
                              listColor
                                  .map((value) => value.colorName)
                                  .where(
                                    (color) =>
                                    color != null,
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
                                var selectValue = listColor.firstWhere(
                                      (e) => e.colorName == v,
                                  orElse:
                                      () => AllColor(colorName: '', colorId: 0),
                                );

                                _color=selectValue;
                                setState(() {

                                });

                              
                              },
                            ),
                          ),
                        ],
                      ),),

                  ],
                ),
                vGap(5),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child:  Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text("Size:",style:headerStyle ),
                          Container(
                            color: Colors.white,
                            child: DropdownSearch<String>(
                              selectedItem:_size==null?"Select Size": _size!.sizeName ?? "Select Size",
                              items:
                                  (filter, infiniteScrollProps) =>
                              listSize
                                  .map((value) => value.sizeName)
                                  .where(
                                    (size) =>
                                    size != null,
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
                                var selectValue = listSize.firstWhere(
                                      (e) => e.sizeName == v,
                                  orElse:
                                      () => AllSize(sizeName: '', sizeId: 0),
                                );

                                _size=selectValue;
                                setState(() {

                                });
                              
                              },
                            ),
                          ),
                        ],
                      ),),
                    hGap(10),
                    Expanded(
                      flex: 1,
                      child:  Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text("Thikness:",style:headerStyle ),
                          Container(
                            color: Colors.white,
                            child: DropdownSearch<String>(
                              selectedItem:_thikness==null?"Select Thikness": _thikness!.thiknessName ?? "Select Size",
                              items:
                                  (filter, infiniteScrollProps) =>
                              listThikness
                                  .map((value) => value.thiknessName)
                                  .where(
                                    (thikness) =>
                                    thikness != null,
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
                                var selectValue = listThikness.firstWhere(
                                      (e) => e.thiknessName == v,
                                  orElse:
                                      () => AllThikness(thiknessName: '', thiknessId: 0),
                                );

                                _thikness=selectValue;
                                setState(() {

                                });
                              
                              },
                            ),
                          ),
                        ],
                      ),),

                  ],
                ),
                vGap(5),

                Row(children: [
                  Expanded(
                    flex: 1,
                    child:  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text("Design:",style:headerStyle ),
                        Container(
                          color: Colors.white,
                          child: DropdownSearch<String>(
                            selectedItem:_desgnCode==null?"Select Design": _desgnCode!.designCodeName ?? "Select Design",
                            items:
                                (filter, infiniteScrollProps) =>
                            listDesignCode
                                .map((value) => value.designCodeName)
                                .where(
                                  (size) =>
                              size != null,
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
                              var selectValue = listDesignCode.firstWhere(
                                    (e) => e.designCodeName == v,
                                orElse:
                                    () => AllDesgnCode(designCodeName: '', designCodeId: 0),
                              );

                              _desgnCode=selectValue;
                              setState(() {

                              });
                            
                            },
                          ),
                        ),
                      ],
                    ),),
                ],),
                vGap(5),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child:  Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text("Rate:",style:headerStyle ),
                         /* CTextFormField(
                            
                            keyboardType: TextInputType.text,
                            controller: rateControlller,
                            borderRadius: 8.0,
                            borderSide: BorderSide(color: cblueColor),
                          ),*/
                          TextFormField(
                            controller: rateControlller,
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
                          Text("Quantity:",style:headerStyle ),
                          TextFormField(
                            controller: quantityController,
                            keyboardType: TextInputType.number, // Ensures only numbers can be entered
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Filters non-numeric input
                            decoration: CommonDecoration.formDecoration,

                          )
                        ],
                      ),),
                    hGap(5),
                    Expanded(
                      flex: 1,
                      child:  Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,


                        children: [
                          InkWell(

                            onTap: (){

                              addData();
                            },
                            child: Container(
                              margin: EdgeInsets.only(top:25,right: 20),
                              padding: EdgeInsets.symmetric(horizontal: 20,vertical: 10),
                            decoration: BoxDecoration(color: cblueColor,
                            borderRadius: BorderRadius.all(Radius.circular(10.0))

                            ),
                              child: Text(
                                isFormEdit?"Update":
                                "ADD",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: 15),),

                            ),
                          )
                        ],
                      ),),
                  ],
                ),
              ],
            ),
            ),
            Divider(),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Table(
                  border: TableBorder.all(),
                  columnWidths: {
                    0:widget.allHardware==null? FixedColumnWidth(40):FixedColumnWidth(150),
                    1: FixedColumnWidth(80),
                    2: FixedColumnWidth(80),
                    3: FixedColumnWidth(80),
                    4: FixedColumnWidth(60),
                    5: FixedColumnWidth(60),
                    6: FixedColumnWidth(60),
                    7: FixedColumnWidth(80),
                    8: FixedColumnWidth(40),
                    9: FixedColumnWidth(60),
                    10: FixedColumnWidth(80),
                  },
                  children: [
                    _buildHeaderRow(),
                    for(int i=0;i<data.length;i++) _buildDataRow(data[i],i),
                    _buildFooterRow(),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: InkWell(
                onTap: (){
                 // Navigator.pop(context,sendValues);
                  Navigator.pop(context,allHardware);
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
        _tableCell("Category", isHeader: true),
        _tableCell("Product", isHeader: true),
        _tableCell("Brand", isHeader: true),
        _tableCell("Color", isHeader: true),
        _tableCell("Design", isHeader: true),
        _tableCell("Size", isHeader: true),
        _tableCell("Thickness", isHeader: true),
        _tableCell("Qty", isHeader: true),
        _tableCell("Rate", isHeader: true),
        _tableCell("Total", isHeader: true),
      ],
    );
  }

  TableRow _buildDataRow(Map<String, dynamic> item,int index) {
    return TableRow(
      children: [
        widget.allHardware==null?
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
        _tableCell(item['Brand']),
        _tableCell(item['Color']),
        _tableCell(item['Design']),
        _tableCell(item['Size']),
        _tableCell(item['Thickness']),
        _tableCell(item['Qty'].toString()),
        _tableCell(item['Rate'].toString()),
        _tableCell(item['Total'].toString()),
      ],
    );
  }

  TableRow _buildFooterRow() {
    int totalSum = data.fold<int>(0, (sum, item) => sum + (item['Total'] as int));
    return TableRow(
      decoration: BoxDecoration(color: Colors.grey[200]),
      children: [
        for (int i = 0; i < 9; i++) _tableCell(""),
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


class AllHardware{
  List<HardwareModel> data=[];
  String sendValues="";
}
class HardwareModel{
  ProductCategory? productCategory;
  AllProduct? allProduct;
  AllBrand? allBrand;
  AllColor? allColor;
  AllSize? allSize;
  AllThikness? thiknes;
  AllDesgnCode? allDesgnCode;
  String? rate;
  String? quanitity;
  String? total;
  HardwareModel({this.productCategory,this.allProduct,this.allBrand,this.allColor,this.allSize,this.thiknes,this.allDesgnCode,this.rate,this.quanitity,this.total});


}
