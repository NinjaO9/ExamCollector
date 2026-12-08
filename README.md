# Exam Collector

This is a simple utility powershell script to handle the collection of a Visual Studio Community solution.

This script assumes:
- That the solution is all contained within its own directory. (Important to keep in mind.)
- That the user is using Windows (or a Windows VM)
- That the user is using Visual Studio Community

## How to Use

The only two things we care about here are the `.bat` and `.ps1` file.

To run the collector, double click the `.bat` file. Afterwards, you will be guided through the collection process.

#### "What is the discriminator?"

The discriminator is just how you will differentiate who's exam is who's. I recommend doing `<name>-labfinal`, but it's really up to you.

### Something to note:

When running the exam collector, exams will automatically be transferred to a subdirectory called "LabFinals". 

If you want to change this, you can edit the .ps1 file's SubmissionRoot field.

To be more clear:

If you run `CollectExam.bat` within `/homeworkFolder/`, the collected exams will be stored within `/homeworkFolder/LabFinals/`.

### Is this safe?

I did everything I could within my knowledge to make this as safe as I can while also allowing this script to be worth using. Transfering files is safe, of course. Deleting files is more at your discression. That being said, I did test it a couple of times on my device and did not run into any issues. Please just be wise when using it, to prevent the accidental deletion of data not related to the exam.

Also, you have the option to move the contents to the recycling bin, if actual deletion is a concern.

#### A little deeper

The deletion would be the only concern I have. When given a solution, the script plans to delete the directory that the solution lives in. This makes sense for the most part, and any student that creates a solution via Visual Studio Community should already be in the clear for this script to work flawlessly. Students that deviate from the traditional path may see some issue when trying to use this script though.

*TLDR*; As long as the solution (and related exam contents) are all within their own directory, then the script can be considered safe. Still, act wisely.

## More questions?

If you want to use this script (and are allowed to), and have any other questions or doubts about how this script works, please reach out. 

## How am I using it?

Considering we expect most students to be using a Windows VM / Visual Studio Community, I will have the script pre-loaded on my flash drive. There, I will simply run the script from the USB drive so that all the exam information is collected automatically. I will also manually review the directories it wants to delete just incase anything wonky goes on.
