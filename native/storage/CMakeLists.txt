cmake_minimum_required(VERSION 3.16)

project(viron-storage LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

find_package(Qt5 5.15 REQUIRED COMPONENTS Core Qml)

set(QT5_QML_INSTALL_DIR "/usr/lib/qt5/qml"
    CACHE PATH "Qt 5 QML import directory")

set(QML_MODULE_DIR "${CMAKE_BINARY_DIR}/qml/Viron/Storage")

add_library(vironstorageplugin MODULE
    StorageVolumes.h
    StorageVolumes.cpp
    SystemTelemetry.h
    SystemTelemetry.cpp
    VironStoragePlugin.cpp
)

target_link_libraries(vironstorageplugin PRIVATE
    Qt5::Core
    Qt5::Qml
)

set_target_properties(vironstorageplugin PROPERTIES
    PREFIX "lib"
    OUTPUT_NAME "vironstorageplugin"
    LIBRARY_OUTPUT_DIRECTORY "${QML_MODULE_DIR}"
)

configure_file(
    "${CMAKE_CURRENT_SOURCE_DIR}/qml/Viron/Storage/qmldir"
    "${QML_MODULE_DIR}/qmldir"
    COPYONLY
)

add_executable(viron-storage-test
    StorageVolumes.h
    StorageVolumes.cpp
    storage-test.cpp
)

target_link_libraries(viron-storage-test PRIVATE
    Qt5::Core
    Qt5::Qml
)

install(
    TARGETS vironstorageplugin
    LIBRARY DESTINATION "${QT5_QML_INSTALL_DIR}/Viron/Storage"
)

install(
    FILES qml/Viron/Storage/qmldir
    DESTINATION "${QT5_QML_INSTALL_DIR}/Viron/Storage"
)
