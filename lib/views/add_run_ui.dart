// ignore_for_file: sort_child_properties_last
 
import 'dart:typed_data';
 
import 'package:flutter_run_tracker_app/models/run.dart';
import 'package:flutter_run_tracker_app/services/run_supabase_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
 
class AddRunUi extends StatefulWidget {
  const AddRunUi({super.key});
 
  @override
  State<AddRunUi> createState() => _AddRunUiState();
}
 
class _AddRunUiState extends State<AddRunUi> {
  //--------- ส่วนของโค้ดคำสั่งเปิดกล้องหรือเปิดแกลอรี่-----------------------
  // สร้างตัวแปร 2 ตัว ไว้เก็บรูปที่ถ่ายหรือเลือกมาเพื่อแสดง กับเพื่อส่งไปที่ supabase
  Uint8List? imageShow;
  XFile? imageUpload;
 
  // สร้างเมธอดเปิดกล้องเพื่อถ่าย
  Future<void> openCamera() async {
    //เปิดกล้องเพื่อถ่าย
    final pickImage = await ImagePicker().pickImage(source: ImageSource.camera);
 
    //เอารูปที่ถ่ายกำหนดให้กับตัวแปร 2 ตัวที่สร้างไว้ แต่ต้องตรวจสอบก่อนว่าเขาได้ถ่ายไหม
    if (pickImage != null) {
      final byte = await pickImage.readAsBytes();
 
      setState(() {
        imageShow = byte;
        imageUpload = pickImage;
      });
    }
  }
 
  // สร้างเมธอดเปิดแกลอรี่เพื่อเลือก
  Future<void> openGallery() async {
    //เปิดแกลอรี่เพื่อเลือก
    final pickImage = await ImagePicker().pickImage(source: ImageSource.gallery);
 
    //เอารูปที่ถ่ายกำหนดให้กับตัวแปร 2 ตัวที่สร้างไว้ แต่ต้องตรวจสอบก่อนว่าเขาได้เลือกไหม
    if (pickImage != null) {
      final byte = await pickImage.readAsBytes();
 
      setState(() {
        imageShow = byte;
        imageUpload = pickImage;
      });
    }
  }
  //-----------------------------------------------------------------
 
  // ------- สร้างตัวควบคุม TextField ----------------------------------
  TextEditingController runWhereCtrl = TextEditingController();
  TextEditingController runPersonCtrl = TextEditingController();
  TextEditingController runDistanceCtrl = TextEditingController();
  //-----------------------------------------------------------------
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // แสดง appBar
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 8, 6, 69),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
          ),
        ),
        title: const Text(
          'Run Tracker (เพิ่ม)',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      // ส่วนของ body
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(55.0),
          child: Center(
            child: Column(
              children: [
                // ณ ตำแหน่งนี้ เราจะมีการตรวจสอบว่าผู้ใช้ได้ถ่ายหรือเลือกรูปไหม ------------------
                imageShow == null
                    ? InkWell(
                        onTap: () {
                          openCamera(); //หรือ openGallery();
                        },
                        child: Icon(
                          Icons.camera_alt,
                          size: MediaQuery.of(context).size.width * 0.5,
                          color: const Color.fromARGB(255, 170, 169, 170),
                        ),
                      )
                    : InkWell(
                        onTap: () {
                          openCamera(); //หรือ openGallery();
                        },
                        child: Image.memory(
                          imageShow!,
                          width: MediaQuery.of(context).size.width * 0.5,
                          height: MediaQuery.of(context).size.width * 0.5,
                          fit: BoxFit.cover,
                        ),
                      ),
                // -----------------------------------------------------------------------
                SizedBox(
                  height: 30,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'วิง่ที่ไหน',
                  ),
                ),
                SizedBox(
                  height: 8,
                ),
                TextField(
                  controller: runWhereCtrl,
                  decoration: InputDecoration(
                    hintText: 'เช่น สวนสาธารณะ, ....',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                    contentPadding: const EdgeInsets.all(10.0),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'วิ่งกับใคร',
                  ),
                ),
                SizedBox(
                  height: 8,
                ),
                TextField(
                  controller: runPersonCtrl,
                  decoration: InputDecoration(
                    hintText: 'เช่น เพื่อน, ครอบครัว, ....',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                    contentPadding: const EdgeInsets.all(10.0),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'ระยะทาง',
                  ),
                ),
                SizedBox(
                  height: 8,
                ),
                TextField(
                  controller: runDistanceCtrl,
                  decoration: InputDecoration(
                    hintText: 'เช่น 1 กม., 5 กม., ....',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                    contentPadding: const EdgeInsets.all(10.0),
                  ),
                ),
                SizedBox(
                  height: 30,
                ),
                // ปุ่มบันทึก
                ElevatedButton(
                  onPressed: () async {
                    // Validate UI ว่าป้อนครบไหม
                    if (runWhereCtrl.text.isEmpty || runPersonCtrl.text.isEmpty || runDistanceCtrl.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('กรุณากรอกข้อมูลให้ครบถ้วน'),
                          backgroundColor: Colors.red,
                          duration: Duration(seconds: 2),
                        ),
                      );
 
                      return;
                    }
 
                    // ตรวจสอบว่าได้ถ่ายหรือเลือกรูปไหม จะได้อัปโหลดรูปไปยัง supabase
                    // สร้างตัวแปรเก็บที่อยู่ไฟล์ที่ได้หากมีการอัปโหลด
                    String imageUrl = '';
                    if(imageShow != null){
                      // ทำการอัปโหลดรูปไปยัง supabase
                      imageUrl = await RunSupabaseService().uploadFile(imageUpload!);
                    }
 
                    // บันทึกข้อมูลที่ป้อนลงตารางในฐานข้อมูล
                    // 1. แพ็กข้อมูลก่อนส่งไปบันทึก
                    Run runData = Run(
                      runWhere: runWhereCtrl.text,
                      runPerson: runPersonCtrl.text,
                      runDistance: int.parse(runDistanceCtrl.text),
                      runImageUrl: imageUrl,
                    );
                    // 2. ส่งข้อมูลไปบันทึก
                    await RunSupabaseService().addRun(runData);
                    // 3. แสดงข้อความแจ้งเตือนว่าบันทึกสำเร็จแล้ว
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('บันทึกข้อมูลสำเร็จ'),
                        backgroundColor: Colors.green,
                        duration: Duration(seconds: 2),
                      ),
                    );
                    // 4. ย้อนหลับไปหน้าก่อนหน้าที่เปิดมา
                    Navigator.pop(context);
                  },
                  child: Text(
                    'บันทึก',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 6, 156, 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                    fixedSize: Size(
                      MediaQuery.of(context).size.width * 0.8,
                      50,
                    ),
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                // ปุ่มยกเลิก
                ElevatedButton(
                  onPressed: () {},
                  child: Text(
                    'ยกเลิก',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 234, 0, 0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                    fixedSize: Size(
                      MediaQuery.of(context).size.width * 0.8,
                      50,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
 
 