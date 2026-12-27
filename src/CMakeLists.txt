ADD_EXECUTABLE(bombmania settings.cpp support.cpp bombmania.cpp player.cpp game.cpp world.cpp controls.cpp)

IF(WIN32)
   TARGET_LINK_LIBRARIES(bombmania ${WIN_LIBS})
ENDIF(WIN32)

IF(UNIX)
   TARGET_LINK_LIBRARIES(bombmania)
ENDIF(UNIX)

TARGET_LINK_LIBRARIES(bombmania module_opengl)
INSTALL(TARGETS bombmania DESTINATION bin)

