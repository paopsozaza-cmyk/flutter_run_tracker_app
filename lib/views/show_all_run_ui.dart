import 'package:flutter_run_tracker_app/services/run_supabase_service.dart';
import 'package:flutter_run_tracker_app/views/add_run_ui.dart';
import 'package:flutter_run_tracker_app/views/update_delete_run_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_run_tracker_app/models/run.dart';

class ShowAllRunUi extends StatefulWidget {
  const ShowAllRunUi({super.key});

  @override
  State<ShowAllRunUi> createState() => _ShowAllRunUiState();
}

class _ShowAllRunUiState extends State<ShowAllRunUi> {
  List<Run>? runDatas = [];

  Future<void> getAllRunDatas() async {
    //เรียกใช้งานคำสั่ง getAllRuns() ของ RunSupabaseService
    final datas = await RunSupabaseService().getAllRuns();

    setState(() {
      runDatas = datas;
    });
  }

  @override
  void initState() {
    getAllRunDatas();

    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF090359),
        title: const Text(
          'Run Tracker',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // เปิดไปหน้า AddRunUi แบบย้อนกลับได้
          await Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (context) => const AddRunUi(),
            ),
          );

          getAllRunDatas();
        },
        backgroundColor: const Color(0xFF090359),
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Center(
          child: Column(
        children: [
          SizedBox(height: 16),
          Image.asset(
            'assets/images/logo.png',
            width: MediaQuery.of(context).size.width * 0.4,
            height: MediaQuery.of(context).size.width * 0.4,
            fit: BoxFit.cover,
          ),
          Text(
            'วิ่งกันเถอะ',
            style: TextStyle(
              fontSize: MediaQuery.of(context).size.width * 0.070,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          //แสดงรายการตาราง run_tb
          SizedBox(height: 30),
          Expanded(
            child: ListView.separated(
              itemCount: runDatas?.length ?? 0,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                return ListTile(
                  onTap: () async {
                    //เปิดไปหน้า UpdateDeleteRunUi() แบบย้อนกลับได้
                    //แต่เวลาย้อนกลับมาเเล้วอย่าลืมไปดึงข้อมูลมาใหม่
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UpdateDeleteRunUi(
                          runData: runDatas![index],
                        ),
                      ),
                    );

                    getAllRunDatas();
                  },
                  title: Text(
                    'วิ่งที่ไหน : ${runDatas![index].runWhere}',
                  ),
                  subtitle: Text(
                    'วิ่งไปกี่โล : ${runDatas![index].runDistance} กม.',
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.green,
                  ),
                  leading: runDatas?[index].runImageUrl != ''
                  ? Image.network(runDatas![index].runImageUrl!,width: 50,height: 50,fit: BoxFit.cover)
                  : Image.asset('assets/images/logo.png',width: 50,height: 50,fit: BoxFit.cover),
                );
              },
            ),
          )
        ],
      )),
    );
  }
}
