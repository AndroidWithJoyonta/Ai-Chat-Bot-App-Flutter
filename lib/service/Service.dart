import 'dart:convert';

import 'package:http/http.dart' as http;

class Service{

 static late  String res;

  static getdata() => res;

  static  Future<void> getData() async{

     final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=AIzaSyBUTipPxPMNZW8XO7w3b4q2gwegM1eYkOQ');

     Map<String, dynamic> bodyParams = {
       "contents": [
         {
           "parts": [
             {"text": "flutter is best"}
           ]
         }
       ]
     };

     final response = await http.post(url,
         headers: {
           'Content-Type': 'application/json',
         },
     body: jsonEncode(bodyParams)
     );

     if(response.statusCode == 200){
       var data = jsonDecode(response.body);

       print('response${data}');
       res = data['candidates'][0]['content']['parts'][0]['text'];

     }else{
       print('response${response.statusCode}');
     }
   }
}