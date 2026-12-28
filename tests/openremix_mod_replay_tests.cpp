#include "document.h"
#if OPENREMIX_FLOW_EMITTERS
#include "scene/physics.h"
#endif
#include "usd/mods.h"
#include "usd/submission.h"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <iostream>
#include <thread>

namespace fs = std::filesystem;
void require(bool condition, const char* message) {
  if (!condition) throw std::runtime_error(message);
}
int main() {
  const auto root = fs::temp_directory_path() / ("toolkit-openremix-replay-" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
  fs::create_directories(root);
  try {
    const auto capture = fs::path(FIXTURE_DIR) / "capture.usda";
    editor::Document document;
    document.create(capture, root / "project.usda");
    const std::string parent = "/RootNode/instances/inst_0123456789ABCDEF_1";
    auto light = document.dispatch({{"op", "add_light"}, {"type", "SphereLight"}, {"translation", {1, 3, 2}}, {"intensity", 5}})["selection"].get<std::string>();
    document.dispatch({{"op", "set_parent"}, {"path", light}, {"parent", parent}});
    auto mesh = document.dispatch({{"op", "add_mesh"}, {"asset", (fs::path(FIXTURE_DIR) / "replacement.usda").string()}, {"translation", {2, 1, 0}}})["selection"].get<std::string>();
    document.dispatch({{"op", "set_parent"}, {"path", mesh}, {"parent", parent}});
#if OPENREMIX_FLOW_EMITTERS
    auto chimney = document.dispatch({{"op", "add_flow_emitter"}, {"kind", "smoke"}, {"parent", parent}})["selection"].get<std::string>();
    document.dispatch({{"op", "transform"}, {"path", chimney}, {"translation", {0, 2, 0}}, {"rotation", {0, 0, 90}}, {"scale", {2, 2, 2}}});
    document.dispatch({{"op", "set_authoring_property"}, {"path", chimney}, {"property", "openremix:flow:velocity"}, {"value", {3, 0, 0}}});
    document.dispatch({{"op", "add_flow_emitter"}, {"kind", "fire"}, {"parent", parent}});
#endif
    const auto composed = document.scene();
    document.package(root / "mods/toolkit");
    remix::NativeResources resources;
    struct Stop { remix::NativeResources& resources; ~Stop() { remix::usd::stopMods(resources); } } stop{resources};
    remix::usd::Submission scene(resources, remix::usd::load({capture.string()}), 1ull << 32);
    remix::usd::startMods(true);
    require(!remix::usd::configureMods((root / "mods").c_str(), 1, 1, false), "configure exported mods");
    for (int i = 0; i < 100; ++i) {
      remix::usd::modBoundary(resources);
      std::this_thread::sleep_for(std::chrono::milliseconds(10));
    }
    require(!*remix::usd::modDiagnostic(), remix::usd::modDiagnostic());
    scene.draw(false, 1);
    require(resources.draws().size() == composed["meshes"].size(), "exported attachments preserve original captured meshes");
    const auto lights = resources.sphereLights();
    require(lights.size() == composed["lights"].size() && lights.size() == 2, "exported light attaches to each captured hash instance");
    std::vector<float> actual, expected;
    for (const auto& light : lights) actual.push_back(light.position[0]);
    for (const auto& light : composed["lights"]) expected.push_back(light["transform"][12]);
    std::sort(actual.begin(), actual.end()); std::sort(expected.begin(), expected.end());
    require(actual == expected, "exported parent-relative transforms match the toolkit viewport");
#if OPENREMIX_FLOW_EMITTERS
    // What the game's loader makes of the effects, against what the viewport is sent.
    remix::scene::PhysicsRegistry::PublishSettings step;
    step.seconds = .02;
    const auto effects = remix::scene::physics().publish(step);
    require(composed["emitters"].size() == 4 && effects.flames.size() == 2 && effects.vapours.size() == 2, "exported effects burn at each captured hash instance");
    for (const auto& emitter : composed["emitters"]) {
      const auto& list = emitter["kind"] == "fire" ? effects.flames : effects.vapours;
      const auto& m = emitter["transform"];
      const auto close = [](double a, double b) { return std::abs(a - b) < 1e-3 * (1 + std::abs(b)); };
      const double scale = std::sqrt(m[0].get<double>() * m[0].get<double>() + m[1].get<double>() * m[1].get<double>() + m[2].get<double>() * m[2].get<double>());
      require(std::any_of(list.begin(), list.end(), [&](const auto& s) {
        bool same = close(s.radius, emitter["radius"].get<double>() * scale) && close(s.density, emitter["strength"].get<double>()) && close(s.shade, emitter["shade"].get<double>());
        for (int k = 0; k < 3; ++k) {
          double speed = 0;
          for (int c = 0; c < 3; ++c) speed += emitter["velocity"][c].get<double>() * m[c * 4 + k].get<double>();
          same = same && close(s.position[k], m[12 + k].get<double>()) && close(s.velocity[k], speed);
        }
        return same;
      }), "an exported effect differs from the toolkit viewport's");
    }
#endif
    resources.finishFrame();
    remix::usd::stopMods(resources);
    fs::remove_all(root);
    std::cout << "Toolkit exported mod capture replay passed\n";
  } catch (const std::exception& e) {
    std::cerr << e.what() << "\nFixtures: " << root << '\n'; return 1;
  } catch (...) {
    std::cerr << "Resource error\nFixtures: " << root << '\n'; return 1;
  }
}
