# Install the data directories as-is, so the layout matches res/ in the source tree
# (the game loads bitmaps/, gui/, levels/, models/ and objects/ relative to its data dir).
INSTALL(DIRECTORY bitmaps gui levels models objects DESTINATION ${BOMBMANIA_DATADIR}
        PATTERN "*.ceed" EXCLUDE)
