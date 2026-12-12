import rasterio

files = {
    "ssp245": "wc2.1_10m_bioc_MIROC6_ssp245_2041-2060.tif",
    "ssp585": "wc2.1_10m_bioc_MIROC6_ssp585_2041-2060.tif",
}
bands_needed = [1, 5, 8, 9, 14]

for ssp, filename in files.items():
    with rasterio.open(filename) as src:
        for b in bands_needed:
            data = src.read(b)
            profile = src.profile
            profile.update(count=1)
            out_name = f"MIROC6_{ssp}_2041-2060_BIO{b}.tif"
            with rasterio.open(out_name, "w", **profile) as dst:
                dst.write(data, 1)
            print(f"Saved {out_name}")

print("Done - 10 files created.")
