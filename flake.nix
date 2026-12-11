{
  description = "Java project with OpenCV camera support";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux"; # Change to "aarch64-linux" if on ARM
      pkgs = import nixpkgs { inherit system; };

      # Override OpenCV to compile the Java JAR and JNI native library
      opencvJava = pkgs.opencv4.overrideAttrs (oldAttrs: {
        nativeBuildInputs = (oldAttrs.nativeBuildInputs or [ ]) ++ [
          pkgs.jdk
          pkgs.ant
          pkgs.python3
        ];
        cmakeFlags = (oldAttrs.cmakeFlags or [ ]) ++ [
          "-DBUILD_opencv_java=ON"
        ];
      });
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          pkgs.jdk
          opencvJava
        ];

        # Automatically locate the generated .jar and .so directory upon entering the shell
        shellHook = ''
          export OPENCV_JAR=$(find ${opencvJava} -name "opencv-*.jar" | head -n 1)
          export OPENCV_LIB=$(dirname $(find ${opencvJava} -name "libopencv_java*.so" | head -n 1))

          # Automatically add the JAR to CLASSPATH so javac/java find it without -cp
          export CLASSPATH=".:$OPENCV_JAR:$CLASSPATH"

          echo "OpenCV JAR: $OPENCV_JAR"
          echo "OpenCV Native Lib: $OPENCV_LIB"
        '';
      };
    };
}
