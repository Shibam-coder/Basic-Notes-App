import 'package:app4/data/local/db_helper.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  //controller
  TextEditingController titlecontroller = TextEditingController();
  TextEditingController desccontroller = TextEditingController();
  List<Map<String, dynamic>> allnotes = [];
  DbHelper? dbRef;
  void initState() {
    super.initState();
    dbRef = DbHelper.getInstance;
    getNotes();
  }

  void getNotes() async {
    allnotes = await dbRef!.getAllnotes();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Notes"), backgroundColor: Colors.blue),

      //viewed notes here -----------
      body: allnotes.isNotEmpty
          ? ListView.builder(
              itemCount: allnotes.length,

              itemBuilder: (_, index) {
                return ListTile(
                  leading: Text("${allnotes[index][DbHelper.COLUMN_NOTE_SNO]}"),
                  title: Text(allnotes[index][DbHelper.COLUMN_NOTE_TITLE]),
                  subtitle: Text(allnotes[index][DbHelper.COLUMN_NOTE_DESC]),
                  trailing: SizedBox(
                    width: 60,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              builder: (context) {
                                titlecontroller.text =
                                    allnotes[index][DbHelper.COLUMN_NOTE_TITLE];

                                desccontroller.text =
                                    allnotes[index][DbHelper.COLUMN_NOTE_DESC];

                                return getBottomSheet(
                                  isupdate: true,
                                  sno:
                                      allnotes[index][DbHelper.COLUMN_NOTE_SNO],
                                );
                              },
                            );
                          },

                          child: Icon(Icons.edit, color: Colors.blue),
                        ),
                        SizedBox(width: 8), //
                        InkWell(
                          onTap: () async {
                            bool check = await dbRef!.deleteNote(
                              msno: allnotes[index][DbHelper.COLUMN_NOTE_SNO],
                            );
                            if (check) {
                              getNotes();
                            }
                          },
                          child: Icon(Icons.delete, color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                );
              },
            )
          : Center(child: Text("No Notes Yet")),

      // Add notes here -----------
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (context) {
              titlecontroller.clear();
              desccontroller.clear();
              return getBottomSheet();
            },
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }

  Widget getBottomSheet({bool isupdate = false, int sno = 0}) {
    return Container(
      width: double.infinity,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              isupdate ? 'Update Note' : 'Add note',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 21),
          //Title box
          Padding(
            padding: const EdgeInsets.all(11.0),
            child: TextField(
              controller: titlecontroller,
              decoration: InputDecoration(
                hint: Text("Enter title here"),
                label: Text("Title*"),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.black),
                  borderRadius: BorderRadius.circular(21),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey),
                  borderRadius: BorderRadius.circular(21),
                ),
              ),
            ),
          ),

          //Description box
          Padding(
            padding: const EdgeInsets.all(11.0),
            child: TextField(
              maxLines: 4,
              controller: desccontroller,
              decoration: InputDecoration(
                hint: Text("Enter description here"),
                label: Text("Description*"),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(21),
                  borderSide: BorderSide(color: Colors.black),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(21),
                  borderSide: BorderSide(color: Colors.grey),
                ),
              ),
            ),
          ),
          Row(
            children: [
              //Add button
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(11),
                    ),
                    side: BorderSide(width: 2, color: Colors.black),
                  ),
                  onPressed: () async {
                    var title = titlecontroller.text;
                    var desc = desccontroller.text;
                    if (title.isNotEmpty && desc.isNotEmpty) {
                      bool check = isupdate
                          ? await dbRef!.updateNote(
                              mtitle: title,
                              mdesc: desc,
                              msno: sno.toString(),
                            )
                          : await dbRef!.addNote(mTtitle: title, mdesc: desc);
                      if (check) {
                        getNotes();
                        Navigator.pop(context);
                      }
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("*Pleasse fill all required blancks"),
                        ),
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: Text(isupdate ? "Update Note" : "Add Note"),
                ),
              ),
              SizedBox(width: 31),

              //Cancel button
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(11),
                    ),
                    side: BorderSide(width: 2, color: Colors.black),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text("Cancel"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
