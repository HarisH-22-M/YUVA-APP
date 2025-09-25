import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'viewpage.dart';
Widget mydrawer(BuildContext context) {
  return SafeArea(
    child: Container(
      color: const Color(0xFF263238),
      child: ListTileTheme(
        textColor: Colors.white,
        iconColor: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            Container(
              width: 128.0,
              height: 128.0,
              margin: const EdgeInsets.only(top: 24.0, bottom: 30.0),
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(
                color: Colors.black26,
                shape: BoxShape.circle,
              ),
              child: Image.asset('assets/profic.jpg', fit: BoxFit.cover),
            ),
            const ListTile(
              leading: Icon(Icons.account_circle_rounded),
              title: Text('Profile'),
            ),
            const ListTile(
              leading: Icon(FontAwesomeIcons.meetup),
              title: Text('Meeting'),
            ),
            GestureDetector(
              onTap: (){
                Navigator.push(context, MaterialPageRoute(builder: (context)=>RequestsPage()));
              },
              child: const ListTile(
                leading: Icon(Icons.note_alt_sharp),
                title: Text('Record'),
              ),
            ),
            const ListTile(
              leading: Icon(Icons.settings),
              title: Text('Settings'),
            ),
            const ListTile(
              leading: Icon(Icons.login_sharp),
              title: Text('Logout'),
            ),
            const Spacer(),
            const DefaultTextStyle(
              style: TextStyle(fontSize: 12, color: Colors.white54),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Text('Terms of Service | Privacy Policy'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}