# Student Result Processing System

## Overview
The **Student Result Processing System** is a menu-driven Assembly Language project developed using **MASM** and the **Irvine32 library**.

The system stores and manages student records including:

- Student Names
- Roll Numbers
- Subject Marks
- Total Marks
- Percentage
- Pass/Fail Result

---

# Features

1. Add Student Record
2. Display All Student Records
3. Search Student by Roll Number
4. Sort Students by Total Marks
5. Calculate Results and Percentage
6. Validate User Input
7. Display Pass/Fail Status
8. Menu-Driven Interface

---

# Technologies Used

- MASM (Microsoft Macro Assembler)
- Irvine32 Library
- Visual Studio / Visual MASM
- x86 Assembly Language

---

# Scenario

A university wants to maintain student records such as names, roll numbers, marks in multiple subjects, and their results. Currently, the department handles records manually, which causes difficulties in data searching, editing, and accuracy.

To overcome these issues, the goal is to design a menu-driven Assembly Language application that stores student data, performs sorting/searching, calculates totals, and displays results.

---

# Problem Statement

Manual result processing leads to:

- Difficulty searching student records
- Problems in calculating totals and percentages
- Errors in data entry and updating
- No automated sorting of data
- Slow processing for large groups of students

The department requires a MASM-based program that performs operations such as:

- Adding students
- Displaying records
- Searching
- Sorting
- Result calculation

---

# Project Objectives

The project aims to:

1. Apply basic assembly language concepts
2. Use loops for repetitive operations
3. Implement arrays and strings
4. Demonstrate flag operations
5. Use conditional jumps
6. Implement base-index addressing modes
7. Create a menu-driven system
8. Store names using 2D arrays
9. Store marks using numeric arrays
10. Perform searching and sorting
11. Use procedures for modular programming
12. Calculate totals and percentages
13. Convert algorithms into assembly code
14. Use Irvine32 procedures and INVOKE

---

# System Requirements

## Functional Requirements

The system should:

- Accept student details
- Store marks
- Display all records
- Search by roll number
- Sort students by marks
- Calculate percentage
- Show pass/fail result

## Software Requirements

- Windows OS
- MASM Assembler
- Irvine32 Library
- Visual Studio / VS Code

---

# Data Structures Used

## Student Names Array

```asm
names BYTE MAX_STUDENTS * NAME_LEN DUP(0)
```

## Roll Numbers Array

```asm
rolls DWORD MAX_STUDENTS DUP(0)
```

## Marks Matrix

```asm
marks DWORD MAX_STUDENTS * SUBJECTS DUP(0)
```

## Totals and Percentages

```asm
totals      DWORD MAX_STUDENTS DUP(0)
percentages DWORD MAX_STUDENTS DUP(0)
```

---

# Procedures Used

| Procedure Name | Purpose |
|---|---|
| `main` | Controls menu-driven system |
| `AddStudent` | Adds new student record |
| `DisplayStudents` | Displays all records |
| `SearchStudent` | Searches student by roll number |
| `SortStudents` | Sorts students by total marks |
| `CalculateResults` | Calculates totals and percentages |
| `PrintRecord` | Displays one student record |
| `PrintNum` | Prints integer value |

---

# Concepts Used

| Course Topic | Implementation |
|---|---|
| Loops | Menu loop, marks loop |
| Conditional Jumps | JE, JL, JGE |
| Arrays | Names, rolls, marks |
| 2D Arrays | Student names and marks |
| Procedures | Modular design |
| Addressing Modes | Indexed addressing |
| Flags | Zero Flag, Sign Flag |
| INVOKE | Procedure calls |
| Irvine32 | Input/output handling |
| Sorting | Bubble Sort |
| Searching | Linear Search |

---

# Algorithm

## Main Menu Algorithm

1. Display menu
2. Read user choice
3. Compare choice
4. Call corresponding procedure
5. Repeat until Exit

---

## Add Student Algorithm

1. Check maximum limit
2. Input student name
3. Input roll number
4. Input marks for subjects
5. Validate marks
6. Store data in arrays
7. Increment student count

---

## Calculate Result Algorithm

1. Traverse marks array
2. Add all subject marks
3. Store total
4. Calculate percentage
5. Store percentage

---

## Search Algorithm

1. Input roll number
2. Compare with stored rolls
3. If found:
   - Display record
4. Else:
   - Show “Record Not Found”

---

## Sorting Algorithm (Bubble Sort)

1. Compare adjacent totals
2. Swap if needed
3. Swap complete record:
   - Name
   - Roll Number
   - Marks
   - Totals
   - Percentages
4. Repeat until sorted

---

# Memory Layout Explanation

| Array | Purpose |
|---|---|
| `names` | Stores names of all students |
| `rolls` | Stores roll numbers |
| `marks` | Stores subject marks |
| `totals` | Stores total marks |
| `percentages` | Stores percentages |

---

# Important Assembly Concepts Demonstrated

## Conditional Jumps

```asm
cmp eax, 40
jl  PR_FAIL
```

## Indexed Addressing

```asm
mov eax, marks[eax*4]
```

## Loops

```asm
loop SS2_NAME_SWAP
```

## INVOKE

```asm
INVOKE AddStudent
```

---

# Result Calculation Formula

```text
Percentage = (Total × 100) / 300
```

Pass Criteria:

```text
Percentage >= 40%
```

---

# Advantages

- Fast processing
- Accurate calculations
- Easy searching
- Automatic sorting
- Reduced manual work
- Better data management

---

# Limitations

- Maximum students limited to 5
- Data stored temporarily in memory
- No file handling
- Console-based interface only

---

# Future Enhancements

- File handling
- Database support
- GUI interface
- Edit/Delete options
- GPA calculation
- More subjects and students

---

# Sample Output

```text
========== STUDENT RESULT SYSTEM ==========
1. Add Student Record
2. Display All Records
3. Search Student by Roll No.
4. Sort Students by Total Marks
5. Calculate Results
6. Exit
```

---

# Conclusion

The Student Result Processing System successfully demonstrates Assembly Language concepts using MASM and Irvine32.

The project provides practical understanding of:

- Arrays
- Procedures
- Sorting
- Searching
- Loops
- Addressing Modes
- Conditional Jumps
- Menu-driven systems