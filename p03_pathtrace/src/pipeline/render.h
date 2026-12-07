//
// Created by stonchev on 12/1/25.
//

#ifndef RENDER_H
#define RENDER_H

#include <atomic>
#include <chrono>
#include <iomanip>
#include <mutex>
#include <thread>

using stopwatch = std::chrono::steady_clock;

class render {
public:
    render(scene& scn) : scn(scn), cam(scn.cam) {
        cam.initialize();
    }

    shared_ptr<image> render_image() {
        img = make_shared<image>(cam.width(), cam.height());

        // figure out how many threads can be used
        num_of_threads = std::fmax(1, std::thread::hardware_concurrency() * 0.9);
        progress = std::vector<float>(num_of_threads);
        start_time = stopwatch::now();
        std::clog << "\x1b[2J" << std::flush;

        // create each thread and render its pixels
        for (int thread_num=0; thread_num < num_of_threads; thread_num++) {
            thread_list.emplace_back(&render::thread_renderer, this, thread_num);
        }

        // create the logging thread
        const int freq = 200;
        std::atomic<bool> done{false};
        std::thread logger([freq, &done, this]() {
            while (!done) {
                auto next_time = stopwatch::now() + std::chrono::milliseconds(freq);
                log_progress();
                std::this_thread::sleep_until(next_time);
            }
        });

        // wait for all threads to finish, then stop the logger
        for (auto &t : thread_list) if (t.joinable()) t.join();
        done = true;
        logger.join();

        log_progress();
        std::clog << "\rDone.                  \n" << "\033[?25h" << std::flush;

        return img;
    }

private:
    scene& scn;
    camera& cam;
    std::shared_ptr<image> img;

    int num_of_threads;                             // number of threads being used
    std::vector<std::thread> thread_list;           // list of threads
    std::mutex mutex;                               // mutex to lock and unlock image for writing
    std::mutex print;                               // mutex used for updating console log
    std::vector<float> progress;                    // stores the progress of each thread
    stopwatch::time_point start_time;               // start time used to calculate elapsed time

    void thread_renderer(const int& thread) {
        image tmp_img(cam.width(), cam.height());

        // raytrace its pixels and save to a temporary image
        for (int y = 0; y < cam.height(); y++) {
            for (int x = thread; x < cam.width(); x+=num_of_threads) {
                tmp_img.set_xy(x, y, cam.raytrace(x, y, scn.world));
            }
            // update thread's progress
            print.lock();
            progress[thread] = (y + 1) / cam.height();
            print.unlock();
        }

        // write to buffer
        mutex.lock();
        for (int y = 0; y < cam.height(); y++) {
            for (int x = thread; x < cam.width(); x+=num_of_threads) {
                img->set_xy(x, y, tmp_img.get_xy(x, y));
            }
        }
        mutex.unlock();
    }

    void log_progress() {
        constexpr int bar_width = 20;
        constexpr int starting_line = 2;

        // go to start line and prepare for printing
        std::clog << "\033[?25l" << std::flush;
        std::clog << "\033[" <<  starting_line << ";0H";

        // count up total progress from all threads
        float total_progress = 0;

        print.lock();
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
        std::clog << "\r" << scn.name << " Progress: " << std::setw(5) << std::fixed << std::setprecision(2) << total_progress / float(num_of_threads) * 100 << "%";

        // show cursor and flush
        std::clog << std::flush;
    }
};

#endif //RENDER_H