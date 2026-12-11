# CI investigation
Run 48707114369: both macOS jobs cancelled after ~15 minutes, empty runner name and steps; log blobs missing (404). Check-run and permissions endpoints unavailable through connector. Root cause not confirmed. Split core to Ubuntu with Swift 6.2 container and add independent Ubuntu runner probe; retain macOS iOS build. Compare outcomes before further changes.
