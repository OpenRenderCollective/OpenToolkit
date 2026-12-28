#pragma once

#include <pxr/base/gf/matrix4d.h>
#include <pxr/usd/usdGeom/xformable.h>

#include <filesystem>
#include <string>

namespace editor {
// The path to store in a layer for a file: relative to the base folder, or
// absolute where no relative path exists (another drive on Windows).
inline std::string relative_path(const std::filesystem::path& path, const std::filesystem::path& base) {
  const auto relative = std::filesystem::relative(path, base);
  return (relative.empty() ? std::filesystem::absolute(path) : relative).generic_string();
}
// Toolkit-compatible static transforms. Matrices with shear retain their full
// matrix representation, since three TRS ops cannot represent them faithfully.
void author_transform(const pxr::UsdGeomXformable& xform, const pxr::GfMatrix4d& matrix, bool reset);
void update_light_extent(pxr::UsdPrim prim);
void replacement_metadata(const pxr::SdfLayerHandle& layer, const pxr::UsdStageRefPtr& stage);
// Normalize publication copies, never the capture or the user's undo history.
void normalize_replacement(const pxr::SdfLayerHandle& layer, const pxr::UsdStageRefPtr& stage);
}
