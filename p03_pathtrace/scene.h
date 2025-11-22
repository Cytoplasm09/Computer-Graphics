//
// Created by stonchev on 11/21/2025.
//

#ifndef SCENE_H
#define SCENE_H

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
        int progress = cam.height() * num_of_threads;   // int from 0-100 showing the progress

        // create each thread and render its pixels
        for (int thread_num=0; thread_num < num_of_threads; thread_num++) {
            thread_list.emplace_back(&scene::thread_renderer, this, std::ref(mutex), std::ref(img), thread_num, num_of_threads, std::ref(progress));
        }

        // wait for all threads to finish
        for (auto &t : thread_list) if (t.joinable()) t.join();

        std::clog << "\rDone.                      \n";
        return img;
    }

    void thread_renderer(std::mutex& mutex, image& img, const int& thread, const int& num_of_threads, int& progress) {
        auto tmp_img = image(img);

        // raytrace its pixels and save to a temporary image
        for (int y = 0; y < cam.height(); y++) {
            for (int x = thread; x < cam.width(); x+=num_of_threads) {
                tmp_img.set_xy(x, y, cam.raytrace(x, y, world));
            }
            std::clog << "\rScanlines remaining: " << --progress << std::flush;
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
};

#endif //SCENE_H