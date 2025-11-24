//
// Created by stonchev on 11/21/2025.
//

#ifndef SCENE_H
#define SCENE_H
#include <iomanip>

using stopwatch = std::chrono::steady_clock;

class scene {
public:
    scene(const scene& other) : cam(other.cam), world(other.world) {}

    scene(const camera& cam, const hittable_list& world) : cam(cam), world(world) {}

    image render() {
        cam.initialize();

        image img = image(cam.width(), cam.height());

        // figure out how many threads can be used
        int num_of_threads = std::fmax(1, std::thread::hardware_concurrency() * 0.9);

        std::vector<std::thread> thread_list;           // list of threads
        std::mutex mutex;                               // mutex to lock and unlock image for writing
        std::vector<float> progress(num_of_threads);    // stores the progress of each thread
        std::mutex print;
        auto start_time = stopwatch::now();

        // create each thread and render its pixels
        for (int thread_num=0; thread_num < num_of_threads; thread_num++) {
            thread_list.emplace_back(&scene::thread_renderer, this, std::ref(mutex), std::ref(img), thread_num,
                                     num_of_threads, std::ref(progress), std::ref(print));
        }

        // create the logging thread
        const int freq = 200;
        std::thread([&print, &progress, start_time, num_of_threads, freq]() {
            while (true) {
                auto next_time = stopwatch::now() + std::chrono::milliseconds(freq);
                log_progress(print, progress, start_time);
                std::this_thread::sleep_until(next_time);
            }
        }).detach();

        // wait for all threads to finish
        for (auto &t : thread_list) if (t.joinable()) t.join();

        std::clog << "\rDone.                  \n" << "\033[?25h" << std::flush;
        return img;
    }

    void thread_renderer(std::mutex& mutex, image& img, const int& thread, const int& num_of_threads, std::vector<float>& progress, std::mutex& print) {
        auto tmp_img = image(img);

        // raytrace its pixels and save to a temporary image
        for (int y = 0; y < cam.height(); y++) {
            for (int x = thread; x < cam.width(); x+=num_of_threads) {
                tmp_img.set_xy(x, y, cam.raytrace(x, y, world));
            }
            // update thread's progress
            print.lock();
            progress[thread] = y / cam.height();
            print.unlock();
        }

        // write to buffer
        mutex.lock();
        for (int y = 0; y < cam.height(); y++) {
            for (int x = thread; x < cam.width(); x+=num_of_threads) {
                img.set_xy(x, y, tmp_img.get_xy(x, y));
            }
        }
        mutex.unlock();
    }

private:
    camera cam;
    hittable_list world;

    static void log_progress(std::mutex& print, const std::vector<float>& progress, const stopwatch::time_point start_time) {
        const int bar_width = 20;
        const int starting_line = 2;

        // go to start line and prepare for printing
        std::clog << "\033[?25l" << std::flush;
        std::clog << "\033[" <<  starting_line << ";0H";

        // count up total progress from all threads
        float total_progress = 0;

        print.lock();
        int num_of_threads = progress.size();
        for (int thread = 0; thread < num_of_threads; thread++) {
            //count up the total progress from all threads
            total_progress += progress[thread];

            // calculate how many filled and unfilled characters
            int filled = std::min(int(progress[thread] * bar_width + 1), bar_width);

            // print out thread with progress bar
            std::clog << "Thread " << std::setw(2) << thread << " progress: ["
            << std::string(filled, '*')
            << std::string(bar_width - filled, '-')
            << "]";

            // move to the next line
            std::clog << "\033[1E";
        }
        print.unlock();

        // calculate the elapsed time
        auto elapsed_time = std::chrono::duration<float>(stopwatch::now() - start_time);

        // print out total progress
        std::clog << "\rTime Elapsed: " << std::fixed << std::setprecision(1) << elapsed_time.count() << " sec";
        std::clog << "\033[1E";
        std::clog << "\rTotal Progress: " << std::setw(5) << std::fixed << std::setprecision(2) << total_progress / float(num_of_threads) * 100 << "%";

        // show cursor and flush
        std::clog << std::flush;
    }
};

#endif //SCENE_H