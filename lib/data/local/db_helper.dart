// ignore_for_file: dead_code

import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  //singleton
  DbHelper._();
  static final DbHelper getInstance = DbHelper._();
  static final String TABLE_NOTE = "note";
  static final String COLUMN_NOTE_SNO = "s_no";
  static final String COLUMN_NOTE_TITLE = "title";
  static final String COLUMN_NOTE_DESC = "desc";
  Database? mydb;

  //open db if path exist then open db else create db
  Future<Database> getDb() async {
    mydb ??= await opendb();
    return mydb!;
    // if (mydb != null) {
    //   return mydb!;
    // } else {
    //   mydb = await opendb();
    //   return mydb!;
    // }
  }

  Future<Database> opendb() async {
    Directory appDir = await getApplicationDocumentsDirectory();
    String dbpath = join(appDir.path, "noteDb.db");
    return await openDatabase(
      dbpath,
      onCreate: (db, version) async {
        //create all your tables here
        await db.execute(
          "CREATE TABLE $TABLE_NOTE ("
          "$COLUMN_NOTE_SNO INTEGER PRIMARY KEY AUTOINCREMENT, "
          "$COLUMN_NOTE_TITLE TEXT, "
          "$COLUMN_NOTE_DESC TEXT"
          ")",
        );
      },
      version: 1,
    );
  }

  //Read all data
  Future<List<Map<String, dynamic>>> getAllnotes() async {
    Database db = await getDb();

    List<Map<String, dynamic>> data = await db.query(TABLE_NOTE);

    return data;
  }

  // all quaries
  //insertion
  Future<bool> addNote({required String mTtitle, required String mdesc}) async {
    var db = await getDb();
    int rowsEffected = await db.insert(TABLE_NOTE, {
      COLUMN_NOTE_TITLE: mTtitle,
      COLUMN_NOTE_DESC: mdesc,
    });
    return rowsEffected > 0;
  }

  //updata
  Future<bool> updateNote({
    required String mtitle,
    required String mdesc,
    required String msno,
  }) async {
    var db = await getDb();
    int rowseffected = await db.update(TABLE_NOTE, {
      COLUMN_NOTE_TITLE: mtitle,
      COLUMN_NOTE_DESC: mdesc,
    }, where: "$COLUMN_NOTE_SNO = $msno");
    return rowseffected > 0;
  }

  ////delete note
  Future<bool> deleteNote({required int msno}) async {
    var db = await getDb();

    int rowseffected = await db.delete(
      TABLE_NOTE,
      where: "$COLUMN_NOTE_SNO = ?",
      whereArgs: ["$msno"],
    );
    return rowseffected > 0;
  }
}
