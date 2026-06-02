// Code implementation of First Come First Serve (FCFS) Scheduling using C

// Key terms and variables:
//
// Arrival Time      = AT
// Completion Time   = CT
// Turn Around Time  = TAT = Service Time + Waiting Time
// Waiting Time      = WT
// Service Time      = ST
// Number of Processes = n

#include <stdio.h> // Standard Input/Output Header

/*
    Functions provided by stdio.h:

    printf()  - Display output
    scanf()   - Read input
    fopen()   - Open file
    fclose()  - Close file
    getchar() - Read a character
    putchar() - Display a character
*/

void waitinTime(int processes[], int n, int st[], int wt[])
{
    wt[0] = 0;

    for (int i = 1; i < n; i++)
    {
        wt[i] = st[i - 1] + wt[i - 1];
    }
}

void turnAroundTime(int processes[], int n, int st[], int wt[], int tat[])
{
    for (int i = 0; i < n; i++)
    {
        tat[i] = st[i] + wt[i];
    }
}

void averageTime(int processes[], int n, int st[])
{
    int wt[n], tat[n];
    int total_wt = 0;
    int totatl_tat = 0;

    // Calculate waiting times
    waitinTime(processes, n, st, wt);

    // Calculate turnaround times
    turnAroundTime(processes, n, st, wt, tat);

    // Display process information
    printf("\nProcess\tService Time\tWaiting Time\tTurn Around Time\n");

    for (int i = 0; i < n; i++)
    {
        total_wt += wt[i];
        totatl_tat += tat[i];

        printf("%d\t%d\t\t%d\t\t%d\n",
               processes[i],
               st[i],
               wt[i],
               tat[i]);
    }

    float s = (float)total_wt / (float)n;
    float t = (float)totatl_tat / (float)n;

    printf("\nAverage Waiting Time = %f\n", s);
    printf("Average Turn Around Time = %f\n", t);
}

int main()
{
    int n;

    printf("Enter the number of processes: ");
    scanf("%d", &n);

    // Process IDs
    int processes[n];

    // Service times
    int st[n];

    printf("\nEnter Process IDs:\n");

    for (int i = 0; i < n; i++)
    {
        printf("Process %d ID: ", i + 1);
        scanf("%d", &processes[i]);
    }

    printf("\nEnter Service Times:\n");

    for (int i = 0; i < n; i++)
    {
        printf("Service Time for Process %d: ", processes[i]);
        scanf("%d", &st[i]);
    }

    // Display entered data
    printf("\nProcess\tService Time\n");

    for (int i = 0; i < n; i++)
    {
        printf("%d\t%d\n", processes[i], st[i]);
    }

    averageTime(processes, n, st);

    return 0;
}