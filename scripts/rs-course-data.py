"""Prepare the data package of the remote sensing course.

Reads the original Landsat composites (Web Mercator, 7 or 6 bands), reprojects them to UTM zone 28N
(EPSG:32628) on one common 30 m grid, names the bands and writes a small zip.
Run with an environment that has rasterio, geopandas and numpy:
    python scripts/rs-course-data.py <source_folder> <output_folder>
"""
import sys, shutil, zipfile
from pathlib import Path
import numpy as np, rasterio, geopandas as gpd
from rasterio.warp import calculate_default_transform, reproject, Resampling
from rasterio.enums import Resampling as R

src_dir, out_dir = Path(sys.argv[1]), Path(sys.argv[2])
CRS = "EPSG:32628"
BANDS = ["Blue", "Green", "Red", "NIR", "SWIR1", "SWIR2"]
if out_dir.exists():
    shutil.rmtree(out_dir)
(out_dir / "images_landsat").mkdir(parents=True)
(out_dir / "study_area").mkdir()
(out_dir / "training").mkdir()

files = ["L05_1985", "L05_1995", "L07_2005", "L08_2015", "L08_2025"]
with rasterio.open(src_dir / "data/images_landsat/L08_2025.tif") as s:
    transform, width, height = calculate_default_transform(s.crs, CRS, s.width, s.height, *s.bounds, resolution=30)
print("grid:", width, "x", height)

for name in files:
    with rasterio.open(src_dir / f"data/images_landsat/{name}.tif") as s:
        data = s.read().astype("float32")
        if s.count == 7:            # Landsat 8 also carried the coastal/aerosol band: drop it
            data = data[1:]
        assert data.shape[0] == 6
        out = np.full((6, height, width), np.nan, dtype="float32")
        for i in range(6):
            reproject(data[i], out[i], src_transform=s.transform, src_crs=s.crs, dst_transform=transform,
                      dst_crs=CRS, resampling=Resampling.bilinear, src_nodata=np.nan, dst_nodata=np.nan)
        profile = dict(driver="GTiff", height=height, width=width, count=6, dtype="float32", crs=CRS,
                       transform=transform, nodata=np.nan, compress="deflate", predictor=3, zlevel=9)
        with rasterio.open(out_dir / "images_landsat" / f"{name}.tif", "w", **profile) as d:
            d.write(out)
            d.descriptions = BANDS
    print(name, "ok")

roi = gpd.read_file(src_dir / "data/zone_detude/zone_detude.gpkg").to_crs(CRS)
roi.to_file(out_dir / "study_area/study_area.gpkg", layer="study_area", driver="GPKG")

pts = gpd.read_file(src_dir / "data/classification_training_dataset/training_dataset2.gpkg").dropna(subset=["class"])
pts = pts.assign(class_id=pts["class"].astype(int))[["class_id", "geometry"]].to_crs(CRS)
pts.to_file(out_dir / "training/training_points_2025.gpkg", layer="training_points", driver="GPKG")
print("points:", len(pts), pts.class_id.value_counts().sort_index().to_dict())
