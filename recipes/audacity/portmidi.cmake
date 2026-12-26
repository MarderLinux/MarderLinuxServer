if(NOT TARGET portmidi::portmidi)
  find_library(PORTMIDI_LIBRARY NAMES portmidi REQUIRED)
  find_path(PORTMIDI_INCLUDE_DIR NAMES portmidi.h REQUIRED)
  add_library(portmidi::portmidi UNKNOWN IMPORTED GLOBAL)
  set_target_properties(portmidi::portmidi PROPERTIES
    IMPORTED_LOCATION "${PORTMIDI_LIBRARY}"
    INTERFACE_INCLUDE_DIRECTORIES "${PORTMIDI_INCLUDE_DIR}")
endif()
