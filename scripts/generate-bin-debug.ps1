  # --enable arg                      enable experimental features (specify 'all'
  #                                   for enabling all available features):
  #                                   fast-csg | fast-csg-safer | fast-csg-debug
  #                                   | manifold | roof | input-driver-dbus |
  #                                   lazy-union | vertex-object-renderers-indexi
  #                                   ng | textmetrics | import-function |
  #                                   predictible-output
  # --camera arg                      camera parameters when exporting png:
  #                                   =translate_x,y,z,rot_x,y,z,dist or
  #                                   =eye_x,y,z,center_x,y,z
  # --autocenter                      adjust camera to look at object's center
  # --viewall                         adjust camera to fit object
  # --imgsize arg                     =width,height of exported png
  # --render arg                      for full geometry evaluation when exporting
  #                                   png
  # --preview arg                     [=throwntogether] -for ThrownTogether
  #                                   preview png
  # --animate arg                     export N animated frames
  # --view arg                        =view options: axes | crosshairs | edges |
  #                                   scales | wireframe

# // Use this camera info:
# Top level object is a list of objects:
#    Objects:    2
# Camera:
  #  Translation: 0.50, 7.50, 1.70
  #  Rotation:    73.28, 0.00, 19.60
  #  Distance:    163.17
  #  FOV:         22.50


cmd /c 'C:\Program Files\OpenSCAD\openscad.exe' `
  --hardwarnings `
  --enable="manifold" `
  --view="axes,scales" `
  --camera="0,7.5,1.7,73.28,0,19.60,163.17" `
  --projection="ortho" `
  -o "test.png" `
  -D `$overlap=0.01 `
  .\opengrid-bin.scad

#one-line version of above:
cmd /c 'C:\Program Files\OpenSCAD\openscad.exe' --hardwarnings --enable="manifold" --view="axes,scales" --camera="0,7.5,1.7,73.28,0,19.60,163.17" --projection="ortho" -o "test.png" -D `$overlap=0.01 .\opengrid-bin.scad
