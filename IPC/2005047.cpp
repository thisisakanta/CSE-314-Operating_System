
#include<bits/stdc++.h>
#include <thread>
#include <vector>
#include <mutex>
#include <condition_variable>
#include <random>
#include <iostream>
#include<atomic>
#include<queue>
#include <chrono>
#include <semaphore.h>
#include "poisson_random.h"
using namespace std;


auto global_start =std::chrono::high_resolution_clock::now();

Poisson_Random random_generator, random_delay_generator;


sem_t gallery1_capacity;   
sem_t corridor_capacity;      
 
pthread_mutex_t print_mutex;         
  
      
const int NUM_STEPS = 3; 
pthread_mutex_t step_mutexes[NUM_STEPS]; 


int N,M,w,x,y,z;
int reader_count=0;
int writer_count=0;
pthread_mutex_t photo_access;
pthread_mutex_t photo_booth_mutex;
pthread_mutex_t reader_lock;
pthread_mutex_t writer_lock;


// Function to generate a Poisson-distributed random number
int get_random_number() {
  // Creates a random device for non-deterministic random number generation
  std::random_device rd;
  // Initializes a random number generator using the random device
  std::mt19937 generator(rd());

  // Lambda value for the Poisson distribution
  double lambda = 10000.234;

  // Defines a Poisson distribution with the given lambda
  std::poisson_distribution<int> poissonDist(lambda);

  // Generates and returns a random number based on the Poisson distribution
  return poissonDist(generator);
}



class ThreadData {
public:
  int visitor_id;
  bool is_premium;
};

void init_semaphore()
{
	sem_init(&gallery1_capacity, 0, 5);  
    sem_init(&corridor_capacity, 0, 3);
	pthread_mutex_init(&print_mutex,0);
    pthread_mutex_init(&photo_access,0);
    pthread_mutex_init(&photo_booth_mutex,0);
    pthread_mutex_init(&reader_lock,0);
    pthread_mutex_init(&writer_lock,0);
    for(int i=0;i<NUM_STEPS;i++){
        pthread_mutex_init(&step_mutexes[i],0);
    }
    global_start =std::chrono::high_resolution_clock::now();

}

void print_log(const string& line) {


    pthread_mutex_lock(&print_mutex);
    cout << line << endl;
    pthread_mutex_unlock(&print_mutex);

}

string get_time() {
    auto now = std::chrono::high_resolution_clock::now();
    auto duration = std::chrono::duration_cast<std::chrono::seconds>(now - global_start);
    return to_string(duration.count());
}


void hallway_visit(int visitor_id, bool is_premium) {
  
    double delay = random_generator.get_random_number()%5;
    this_thread::sleep_for( std::chrono::milliseconds(static_cast<int>(delay * 1000)));//random delay before AB hallway
    print_log("Visitor " + to_string(visitor_id) + " has arrived at A at timestamp " + get_time());

    this_thread::sleep_for( std::chrono::milliseconds(w * 1000));
    print_log("Visitor " + to_string(visitor_id) + " has arrived at B at timestamp " + get_time());
}

void staircase_visit(int visitor_id){

        pthread_mutex_lock(&step_mutexes[0]);

        print_log("Visitor " + to_string(visitor_id) + " is at step 1 at timestamp " + get_time());

        this_thread::sleep_for( std::chrono::milliseconds(1000));

        pthread_mutex_lock(&step_mutexes[1]);
        
        pthread_mutex_unlock(&step_mutexes[0]);

        print_log("Visitor " + to_string(visitor_id) + " is at step 2 at timestamp " + get_time());

        this_thread::sleep_for( std::chrono::milliseconds(1000));

        pthread_mutex_lock(&step_mutexes[2]);

       
        pthread_mutex_unlock(&step_mutexes[1]);
        print_log("Visitor " + to_string(visitor_id) + " is at step 3 at timestamp " + get_time());

        this_thread::sleep_for( std::chrono::milliseconds(1000));

        sem_wait(&gallery1_capacity);
       
        pthread_mutex_unlock(&step_mutexes[2]);
        print_log("Visitor " + to_string(visitor_id) + " is at C (entered Gallery 1) at timestamp " + get_time());


}

void gallery1_visit(int visitor_id) {
  
    this_thread::sleep_for( std::chrono::milliseconds(x * 1000));
    sem_wait(&corridor_capacity);  
    print_log("Visitor " + to_string(visitor_id) + " is at D (exiting Gallery 1) at timestamp " + get_time());
    sem_post(&gallery1_capacity);

}
void corridor_visit(int visitor_id){
    
    
    double delay = random_generator.get_random_number()%5;
    this_thread::sleep_for( std::chrono::milliseconds(static_cast<int>(delay * 1000)));//random delay before DE corridor

    print_log("Visitor " + to_string(visitor_id) + " is at E (entered Gallery 2) at timestamp " + get_time());
    sem_post(&corridor_capacity);  
}

void gallery2_visit(int visitor_id){
    
    this_thread::sleep_for(std::chrono::milliseconds(y*1000)); 
    print_log("Visitor " + to_string(visitor_id) + " is about to enter the photo booth at timestamp " + get_time());

   
    //we can control here using some sleep so that our premium visitor can get the chance.
    //if(!is_premium){
    //   this_thread::sleep_for(std::chrono::milliseconds(3000));   
    //
    //}
}

void photobooth_visit(int visitor_id,bool is_premium){
    if(!is_premium){
        pthread_mutex_lock(&photo_access);
        pthread_mutex_lock(&reader_lock);
        reader_count++;
        if(reader_count==1) pthread_mutex_lock(&photo_booth_mutex);
        pthread_mutex_unlock(&reader_lock);
        pthread_mutex_unlock(&photo_access);
        
        //if(writer_count==1) photo_access.lock();

        print_log("Visitor " + to_string(visitor_id) + " is in the photo booth at timestamp " + get_time());
        this_thread::sleep_for(std::chrono::milliseconds(z*1000));
        print_log("Visitor " + to_string(visitor_id) + " exits from  the photo booth at timestamp " + get_time());//to check the photobooth occupancy
        
        pthread_mutex_lock(&reader_lock);
        reader_count--;
        if(reader_count==0) pthread_mutex_unlock(&photo_booth_mutex);
        pthread_mutex_unlock(&reader_lock);
    }
    else{
        pthread_mutex_lock(&writer_lock);
        writer_count++;
        if(writer_count==1) pthread_mutex_lock(&photo_access);
        pthread_mutex_unlock(&writer_lock);

        pthread_mutex_lock(&photo_booth_mutex);
        print_log("Visitor " + to_string(visitor_id) + " is in the photo booth at timestamp " + get_time());
        this_thread::sleep_for(std::chrono::milliseconds(z*1000));
        print_log("Visitor " + to_string(visitor_id) + " exits from  the photo booth at timestamp " + get_time());//to check the photobooth occupancy
        pthread_mutex_unlock(&photo_booth_mutex);

        pthread_mutex_lock(&writer_lock);
        writer_count--;
        if(writer_count==0) pthread_mutex_unlock(&photo_access);
        pthread_mutex_unlock(&writer_lock);

    }
    
}
void *visitor_thread(void *arg) {
    ThreadData *data = (ThreadData *)arg;
    int visitor_id=data->visitor_id;
    bool is_premium=data->is_premium;
    hallway_visit(visitor_id, is_premium);
    staircase_visit(visitor_id);
    gallery1_visit(visitor_id);
    corridor_visit(visitor_id);
    gallery2_visit(visitor_id);
    photobooth_visit(visitor_id, is_premium);

    return NULL;
}

int main(int argc, char* argv[]) {
    

    if (argc != 7) {
        cerr << "Command: " << argv[0] << " <N> <M> <w> <x> <y> <z>" << endl;
        return 1;
    }

    N = stoi(argv[1]);
    M = stoi(argv[2]);
    w = stoi(argv[3]);
    x = stoi(argv[4]);
    y = stoi(argv[5]);
    z = stoi(argv[6]);

   
    init_semaphore();

   

    pthread_t threads[M+N];
    ThreadData data[M+N];
    int k=0;

       
    for (int i = 0; i<M+N; ++i) {
        if(i<N){
            data[i].visitor_id = 1001 + i;
            data[i].is_premium=false;
            pthread_create(&threads[i], NULL,visitor_thread,(void *)&data[i]);
        }
        else{
            data[i].visitor_id = 2001 + k;
            data[i].is_premium=true;
            k++;
            pthread_create(&threads[i], NULL,visitor_thread,(void *)&data[i]);
        }
    }

    while(1);
    //  for (int i = 0; i < M; i++) {
    //     pthread_join(threads[i], NULL); // Wait for each thread to finish
    // }

    return 0;
}