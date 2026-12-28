// OpenRemix's fire, smoke and steam (openremix:flow:*): authored, attached,
// edited, undone and packaged like a light.
#include "document.h"
#include <chrono>
#include <cmath>
#include <iostream>
#include <pxr/usd/usd/attribute.h>
#include <pxr/usd/usd/primRange.h>
#include <pxr/usd/usdGeom/metrics.h>

using editor::Json;
namespace fs = std::filesystem;
PXR_NAMESPACE_USING_DIRECTIVE
namespace {
void check(bool condition, const char* message) { if (!condition) throw std::runtime_error(message); }
bool close_to(double a, double b) { return std::abs(a - b) < 1e-4 * std::max(1., std::abs(b)); }
}
int main() {
  const auto root = fs::temp_directory_path() / ("remix-flow-emitters-" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
  try {
    editor::Document doc; doc.create(fs::path(FIXTURE_DIR) / "capture.usda", root / "project.usda");
    check(!doc.scene().contains("emitters"), "A scene without effects must be as it was");
    auto edit = [&](const Json& request, const std::string& kind = "lights") {
      auto result = doc.dispatch(request);
      check(result.at("scene_update") == kind, ("Wrong update classification for " + request.at("op").get<std::string>() + ": " + result.at("scene_update").dump()).c_str());
      check(doc.dispatch({{"op", "lights"}}).value("emitters", Json::array()) == doc.scene().value("emitters", Json::array()),
            "Quick updates must match full scene composition");
      return result;
    };
    const double metre = 1 / UsdGeomGetStageMetersPerUnit(doc.stage());
    auto fire = edit({{"op", "add_flow_emitter"}, {"kind", "fire"}, {"translation", {0, 3, 0}}}).at("selection").get<std::string>();
    auto emitters = doc.scene().at("emitters");
    check(emitters.size() == 1 && emitters[0].at("kind") == "fire" && emitters[0].at("id") == fire, "A new fire must be in the scene");
    check(close_to(emitters[0].at("radius").get<double>(), .3 * metre), "A new fire's size must follow the stage's units");
    check(close_to(emitters[0].at("transform")[13].get<double>(), 3), "A new fire must be where it was put");
    const auto details = doc.inspect(fire).at("authoring");
    check(details.at("kind") == "effect", "An effect must be told from other objects");
    size_t fields = 0;
    for (const auto& field : details.at("fields")) if (field.at("property").get<std::string>().rfind("openremix:flow:", 0) == 0) {
      ++fields;
      check(field.at("runtimes") == Json::array({"openremix", "remix_plus"}) && !field.at("tooltip").get<std::string>().empty(), "Effect fields must name their runtime");
      check(field.at("property") != "openremix:flow:shade", "A fire has no shade");
    }
    check(fields == 6, "An effect's fields are missing");
    // To smoke, darker, off and on.
    edit({{"op", "set_authoring_property"}, {"path", fire}, {"property", "openremix:flow:kind"}, {"value", "smoke"}});
    edit({{"op", "set_authoring_property"}, {"path", fire}, {"property", "openremix:flow:shade"}, {"value", .1}});
    edit({{"op", "set_authoring_property"}, {"path", fire}, {"property", "openremix:flow:velocity"}, {"value", {0, 2, 0}}});
    emitters = doc.scene().at("emitters");
    check(emitters[0].at("kind") == "smoke" && close_to(emitters[0].at("shade").get<double>(), .1) && emitters[0].at("velocity")[1] == 2, "Edits to an effect were lost");
    bool rejected = false;
    try { doc.dispatch({{"op", "set_authoring_property"}, {"path", fire}, {"property", "openremix:flow:kind"}, {"value", "lava"}}); } catch (const std::exception&) { rejected = true; }
    check(rejected, "A kind the runtime does not know was taken");
    rejected = false;
    try { doc.dispatch({{"op", "set_authoring_property"}, {"path", fire}, {"property", "openremix:flow:strength"}, {"value", 9}}); } catch (const std::exception&) { rejected = true; }
    check(rejected, "A strength out of range was taken");
    edit({{"op", "set_authoring_property"}, {"path", fire}, {"property", "openremix:flow:enabled"}, {"value", false}});
    check(!doc.scene().contains("emitters"), "An effect turned off was still shown");
    edit({{"op", "undo"}}); check(doc.scene().at("emitters").size() == 1, "Undo must bring an effect back");
    edit({{"op", "visibility"}, {"path", fire}, {"visible", false}});
    check(!doc.scene().contains("emitters"), "A hidden effect was still shown");
    edit({{"op", "undo"}});
    // On a captured mesh: every instance of it has one.
    const std::string instance = "/RootNode/instances/inst_0123456789ABCDEF_0";
    auto attached = edit({{"op", "set_parent"}, {"path", fire}, {"parent", instance}}).at("selection").get<std::string>();
    check(doc.scene().at("emitters").size() == 2, "An attached effect must show on every instance");
    auto steam = edit({{"op", "add_flow_emitter"}, {"kind", "steam"}, {"parent", instance}}).at("selection").get<std::string>();
    check(doc.scene().at("emitters").size() == 4 && doc.inspect(steam).value("mesh_replacement", Json()).empty(), "A new effect on a mesh must be an attachment, not a replacement");
    auto copy = edit({{"op", "duplicate"}, {"path", steam}}).at("selection").get<std::string>();
    check(doc.scene().at("emitters").size() == 6, "A duplicated effect is missing");
    edit({{"op", "delete"}, {"path", copy}});
    check(doc.scene().at("emitters").size() == 4, "A deleted effect stayed");
    // What the game loads: the attributes, under the mesh's own hash.
    doc.dispatch({{"op", "save"}});
    doc.dispatch({{"op", "package"}, {"path", (root / "mod").string()}});
    auto mod = UsdStage::Open((root / "mod" / "mod.usda").string());
    check(bool(mod), "The packaged mod did not open");
    size_t packaged = 0;
    for (auto prim : mod->TraverseAll()) if (editor::is_flow_emitter(prim) && prim.IsActive()) {
      ++packaged;
      check(prim.GetPath().GetString().rfind("/RootNode/meshes/mesh_0123456789ABCDEF/", 0) == 0, "A packaged effect is not under its mesh");
    }
    check(packaged == 2, "The packaged mod lacks its effects");
    int preserve = 0;
    mod->GetPrimAtPath(SdfPath("/RootNode/meshes/mesh_0123456789ABCDEF")).GetAttribute(TfToken("preserveOriginalDrawCall")).Get(&preserve);
    check(preserve == 1, "An attached effect must keep the game's mesh");
    fs::remove_all(root);
    std::cout << "Flow emitter tests passed\n";
    return 0;
  } catch (const std::exception& error) { std::cerr << error.what() << "\nFixtures: " << root << '\n'; return 1; }
}
