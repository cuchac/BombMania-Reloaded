#INCLUDE_DIRECTORIES(${CMAKE_SOURCE_DIR})
add_library (objectLoader 3dsloader.cpp mat_vect.cpp object.cpp texture.cpp loader.cpp)

IF(WIN32)
	FIND_PACKAGE(PNG REQUIRED)
	INCLUDE_DIRECTORIES(${PNG_INCLUDE_DIRS})
	TARGET_LINK_LIBRARIES(objectLoader xml ${PNG_LIBRARIES} opengl32 glu32)
ENDIF(WIN32)

IF(UNIX)

   find_package(PkgConfig REQUIRED)

   pkg_check_modules(OL_DEPS REQUIRED gl libpng)

   INCLUDE_DIRECTORIES(${OL_DEPS_INCLUDE_DIRS})
   TARGET_LINK_LIBRARIES(objectLoader xml ${OL_DEPS_LIBRARIES})

ENDIF(UNIX)


