PROJECT(bombmania)

cmake_minimum_required(VERSION 2.6)

#if you don't want the full compiler output, remove the following line
SET(CMAKE_VERBOSE_MAKEFILE ON)

# Set version
SET(BOMBMANIA_VERSION 0.2)

# Set full name with version
SET(BOMBMANIA_NAME ${PROJECT_NAME})
SET(BOMBMANIA_FULLNAME ${PROJECT_NAME}-0.2)

SET(BOMBMANIA_DATADIR share/${BOMBMANIA_FULLNAME}/)
SET(BOMBMANIA_DATADIR_RELATIVE ../${BOMBMANIA_DATADIR}/)

#Add uninstall target
CONFIGURE_FILE(
  "${CMAKE_CURRENT_SOURCE_DIR}/cmake_uninstall.cmake.in"
  "${CMAKE_CURRENT_BINARY_DIR}/cmake_uninstall.cmake"
  IMMEDIATE @ONLY)

ADD_CUSTOM_TARGET(uninstall
  "${CMAKE_COMMAND}" -P "${CMAKE_CURRENT_BINARY_DIR}/cmake_uninstall.cmake")

#add definitions, compiler switches, etc.
IF(UNIX)
   ADD_DEFINITIONS(-Wall)
ENDIF(UNIX)

IF(WIN32)
   # NOMB: windows.h would otherwise #define MessageBox, clashing with our MessageBox class
   ADD_DEFINITIONS(-DNOMB -DWIN32_LEAN_AND_MEAN -DNOMINMAX)
   # Dependencies (CEGUI, freeglut, GLEW) are expected in CMAKE_PREFIX_PATH,
   # e.g. a MinGW-w64 cross-compile prefix. See Dockerfile.windows.
   FIND_PATH(CEGUI_INCLUDE_DIR CEGUI/CEGUI.h PATH_SUFFIXES cegui-0 REQUIRED)
   FIND_PATH(GLUT_INCLUDE_DIR GL/glut.h REQUIRED)
   FIND_LIBRARY(CEGUI_BASE_LIB NAMES CEGUIBase-0 libCEGUIBase-0 REQUIRED)
   FIND_LIBRARY(CEGUI_GL_LIB NAMES CEGUIOpenGLRenderer-0 libCEGUIOpenGLRenderer-0 REQUIRED)
   FIND_LIBRARY(GLUT_LIB NAMES freeglut glut REQUIRED)
   INCLUDE_DIRECTORIES(${CEGUI_INCLUDE_DIR} ${GLUT_INCLUDE_DIR})
   SET(WIN_LIBS ${CEGUI_GL_LIB} ${CEGUI_BASE_LIB} ${GLUT_LIB} opengl32 glu32)
ENDIF(WIN32)

INCLUDE_DIRECTORIES(${CMAKE_SOURCE_DIR}/include)

# Generate config.h
CONFIGURE_FILE(config.h.cmake config.h)
ADD_DEFINITIONS(-D_HAVE_CONFIG)
INCLUDE_DIRECTORIES(${CMAKE_BINARY_DIR})

add_subdirectory (lib)
add_subdirectory (src)
add_subdirectory (res)

