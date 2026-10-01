#include <iostream>
using namespace std;

class Student{
    public:
    int roll;
    float marks;
    Student(){
        roll = 0;
        marks = 0;
        cout<<"Student created"<<endl;
    }
    void Display()
    {
        cout<<"Roll: "<<roll<<endl;
        cout<<"Marks: "<<marks<<endl;
    }
    ~Student(){
        cout<<"Student destroyed"<<endl;
    }
};

int main()
{
    Student s;
    s.roll = 101;
    s.marks = 95.5;
    s.Display();
    return 0;
}