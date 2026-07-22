import 'package:args/args.dart';
import 'dart:io';

String prompt(String message) {
  stdout.write('$message ');
  String? input = stdin.readLineSync();
  return input?.trim() ?? '';
}

void main(List<String> arguments) {
  String age = prompt("quelle age as tu?");
  print('tu as'+' '+age);
  for(int i=0; i<3;i++){
    print(i);
  }
}
