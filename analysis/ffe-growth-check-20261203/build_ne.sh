#!/bin/bash
# Build official FVSne (USFS ForestVegetationSimulator 5315d09) with FFE. Deviations from stock: cmake_minimum_required 4.3 -> 3.30; variant glob FVSbc -> FVSne.
set -e
export PATH=$HOME/opt/cmake/bin:$PATH
R=$(ls -d $HOME/jobs/fvs_ffe_check_20261203/src/Forest*)
cd $R/bin
sed -i 's/cmake_minimum_required(VERSION 4.3)/cmake_minimum_required(VERSION 3.30)/; s/file(GLOB tobuild FVSbc_sourceList.txt)/file(GLOB tobuild FVSne_sourceList.txt)/' CMakeLists.txt
cmake -G "Unix Makefiles" -DCMAKE_BUILD_TYPE=Release .
cd FVSne_CmakeDir
cmake -G "Unix Makefiles" -DCMAKE_BUILD_TYPE=Release .
make -j1
find . -maxdepth 2 \( -name 'FVSne' -o -name '*.so' \) -type f -printf '%p %s\n'
echo done
