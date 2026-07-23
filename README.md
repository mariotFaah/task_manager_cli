# CLI Task Manager

Hey there! Welcome to my **CLI Task Manager** written in pure Dart! 

I built this little command-line tool to help keep life organized without any shiny Flutter UI getting in the way — just pure, delicious terminal logic.

![image](image.png)
---

##  What Can It Do?

Add Tasks: Add standard tasks or mark them as **URGENT** (because some things just can't wait!).
Set Priorities: Tag tasks as `low`, `medium`, or `high`.
Deadlines: Set optional due dates so you don't forget grand-mom's birthday.
List & Sort:View your tasks sorted neatly by priority or deadline.
Mark as Done: Feel that sweet dopamine rush when cross off a completed task!
Delete Tasks: Poof! Gone.
Local Persistence: Everything saves automatically into a local `data/tasks.json` file. No cloud required!

---

## Under The Hood (The Techy Stuff)

Even though it looks simple on the outside, under the hood it's packed with cool Dart concepts:

* **Object-Oriented Goodness:** Abstract base class `Task` extended by `StandardTask` and `UrgentTask`.
* **Interfaces & Generics:** Clean architecture using a generic `Repository<T>` interface.
* **Custom Exception Handling:** Classy error messages using custom exceptions like `TaskNotFoundException`.
* **JSON File I/O:** Reading and writing data locally with `dart:io` and `dart:convert`.

---


1. Clone & Fetch Dependencies

First, grab the code and install the dependencies:

```bash
git clone <https://github.com/mariotFaah/task_manager_cli>
cd task_manager
dart pub get
```

2. Launch the Application

Fire up the task manager right in your terminal:
```Bash
dart run bin/task_manager.dart
```
Follow the on-screen prompt and start managing those tasks! 
Running the Tests

Yep, we've got tests too! To make sure everything works smoothly without breaking a sweat, run:
Bash
```bash
dart test
```