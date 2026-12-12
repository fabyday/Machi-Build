if(DEFINED CMAKE_SCRIPT_MODE_FILE)
    # message(STATUS "ScriptMode")
    include("${CMAKE_CURRENT_LIST_DIR}/machi_definitions.cmake")
endif()

set(MACHI_MODULE_PREFIX "MACHI_MODULE")
set(MACHI_MODULES_KEY "MACHI_MODULES")

# ##################################################################################################
function(set_module_property MODULE KEY)
    set_property(GLOBAL PROPERTY ${MACHI_MODULE_PREFIX}_${MODULE}_${KEY} ${ARGN})
    set_property(GLOBAL APPEND PROPERTY ${MACHI_MODULE_PREFIX}_${MODULE}_KEYS "${KEY}")
endfunction()

function(has_module OUTPUT MODULE)
    get_property(MODULES GLOBAL PROPERTY "${MACHI_MODULES_KEY}")

    if("${MODULE}" IN_LIST MODULES)
        set(${OUTPUT}
            TRUE
            PARENT_SCOPE
        )
    else()
        set(${OUTPUT}
            FALSE
            PARENT_SCOPE
        )
    endif()
endfunction()

function(get_module_property OUTPUT MODULE KEY)
    get_property(VALUE GLOBAL PROPERTY ${MACHI_MODULE_PREFIX}_${MODULE}_${KEY})
    set(${OUTPUT}
        ${VALUE}
        PARENT_SCOPE
    )
endfunction()

function(get_module_keys OUTPUT MODULE)
    get_property(VALUE GLOBAL PROPERTY ${MACHI_MODULE_PREFIX}_${MODULE}_KEYS)
    set(OUTPUT
        ${VALUE}
        PARENT_SCOPE
    )
endfunction()


function(machi_add_module_directory DIRECTORY)
    cmake_parse_arguments(
        PARSE_ARGV 1 ARG "RECURSIVE" "" ""
    )

    get_filename_component(ROOT
        "${DIRECTORY}"
        ABSOLUTE
        BASE_DIR "${CMAKE_CURRENT_LIST_DIR}"
    )

    if(ARG_RECURSIVE)
        file(GLOB_RECURSE MODULE_FILES
            CONFIGURE_DEPENDS
            "${ROOT}/MachiModule.cmake"
        )
    else()
        set(MODULE_FILES "${ROOT}/MachiModule.cmake")
    endif()

    foreach(MODULE_FILE IN LISTS MODULE_FILES)
        include("${MODULE_FILE}")
    endforeach()
endfunction()

#[[


create_vitual_include_path(${CMAKE_BINARY_DIR} ModuleName)

    INCLUDE_ROOT : 
    MODULE_DIRECTORY : 

]]#

function(create_virtual_include_path INCLUDE_ROOT MODULE_DIRECTORY)
    file(MAKE_DIRECTORY ${INCLUDE_ROOT})
    file(CREATE_LINK "${MODULE_DIRECTORY}/Public"
        "${INCLUDE_ROOT}/${MODULE_NAME}"
    )
endfunction()

# ##################################################################################################
function(register_module MODULE)
    get_property(MODULES GLOBAL PROPERTY ${MACHI_MODULES_KEY})

    if(${MODULE} IN_LIST MODULES)
        message(FATAL_ERROR "Module ${MODULE} is already registered.")
    endif()

    set_property(GLOBAL APPEND PROPERTY ${MACHI_MODULES_KEY} ${MODULE})
endfunction()

# ##################################################################################################
#[[
this is not build and configure exact Libraries and Executables,s
function make collection for bulid
when Developer explicitly call machi_build() in CMakeLists.txt

    machi_add_module(
        TARGET_NAME <target_name>
        SOURCES <source1>;<source2>;...
        MODULES <module1>;<module2>;...
        EXCLUDE_MODULES <module3>;<module4>;...
        DEFINES <define1>;<define2>;...
    )


    TARGET_NAME : name of the target to build
    SOURCES : list of source files to build
    MODULES : list of modules to build
    EXCLUDE_MODULES : list of modules to exclude from build
    DEFINES : list of preprocessor defines to use when building


    LIBRARIES : this is CMake Library targets
    INLCUDE_DIRS : inlcude dirs


    PUBLIC_HEADERS : reveal header to related modules 
    PRIVATE_HEADERS : 


    COMPILE_OPTIONS : Compiler Options
    LINKER_OPTIONS : Linker Options
]]
# ##################################################################################################
function(machi_add_module)
    set(OptionalArgs)
    set(oneValueArgs TARGET_NAME)
    set(multiValueArgs
        SOURCES
        MODULES
        EXCLUDE_MODULES
        DEFINES

        INCLUDE_DIRS
        LIBRARIES

        PUBLIC_HEADER_BASE_DIRS
        PUBLIC_HEADERS

        COMPILE_OPTIONS
        LINKER_OPTIONS


        RESOURCES
        RUNTIME_DEPENDENCIES

        # PLATFORM 
    )

    # machi_resolve_name()
    cmake_parse_arguments(
        PARSE_ARGV 0 "ARG" "${OptionalArgs}" "${oneValueArgs}" "${multiValueArgs}"
    )

    if(NOT ARG_TARGET_NAME)
        message(FATAL_ERROR "TARGET_NAME is required")
    endif()

    register_module(${ARG_TARGET_NAME})

    foreach(KEY IN LISTS multiValueArgs OptionalArgs)
        message("${KEY} ${ARG_${KEY}}")
        set_module_property(${ARG_TARGET_NAME} "${KEY}" ${ARG_${KEY}})

        # set_property(GLOBAL PROPERTY "MACHI_MODULE_${${PREFIX}_TARGET_NAME}_${KEY}"
        # "${${PREFIX}_${KEY}}")
    endforeach()

    set_module_property(${ARG_TARGET_NAME} "DIRECTORY" "${CMAKE_CURRENT_SOURCE_DIR}")

    if(ARG_SOURCES)
        set_module_property(${ARG_TARGET_NAME} SOURCE ${ARG_SOURCES})
    endif()

    if(ARG_MODULES)
        set_module_property(${ARG_TARGET_NAME} MODULES ${ARG_MODULES})
    endif()

    if(ARG_DEFINES)
        set_module_property(${ARG_TARGET_NAME} DEFINES ${ARG_DEFINES})
    endif()



    # PUBLIC_HEADER_BASE_DIRS
    if(ARG_PUBLIC_HEADER_BASE_DIRS)
        set_module_property(${ARG_TARGET_NAME} PUBLIC_HEADER_BASE_DIRS ${ARG_PUBLIC_HEADER_BASE_DIRS})
    endif()
    # 
    
    if(ARG_PUBLIC_HEADERS)
        set_module_property(${ARG_TARGET_NAME} PUBLIC_HEADERS ${ARG_PUBLIC_HEADERS})
    endif()

    #   COMPILE_OPTIONS 
    
    
    if(ARG_COMPILE_OPTIONS)
        set_module_property(${ARG_TARGET_NAME} COMPILE_OPTIONS ${ARG_COMPILE_OPTIONS})
    endif()
    # 
    
    
    if(ARG_LINKER_OPTIONS)
        set_module_property(${ARG_TARGET_NAME} LINKER_OPTIONS ${ARG_LINKER_OPTIONS})
    endif()


    # INCLUDE_DIRS
    
    
    if(ARG_INCLUDE_DIRS)
        set_module_property(${ARG_TARGET_NAME} INCLUDE_DIRS ${ARG_INCLUDE_DIRS})
    endif()
    
    if(ARG_LIBRARIES)
        set_module_property(${ARG_TARGET_NAME} LIBRARIES ${ARG_LIBRARIES})
    endif()

    if(ARG_RESOURCES)
        set_module_property(${ARG_TARGET_NAME} RESOURCES ${ARG_RESOURCES})
    endif()
    
    if(ARG_RUNTIME_DEPENDENCIES)
        set_module_property(${ARG_TARGET_NAME} RUNTIME_DEPENDENCIES ${ARG_RUNTIME_DEPENDENCIES})
    endif()

endfunction()

# ##################################################################################################
#[[

    Visualize the information of a module
    machi_get_module_info(
        MODULE_NAME <module_name>
    )

    MODULE_NAME : name of the module to get info about
]]
# ##################################################################################################
function(machi_get_module_info MODULE_NAME)
    get_property(MODULES GLOBAL PROPERTY MACHI_MODULES)

    if(NOT ${MODULE_NAME} IN_LIST MODULES)
        message(FATAL_ERROR "Module ${MODULE_NAME} is not defined")
    endif()

    get_module_property(VALUE "${MODULE_NAME}" KEYS)
    message(STATUS "${MODULE_NAME}'s PROPERTIES")

    foreach(KEY IN LISTS VALUE)
        get_module_property(VALUE ${MODULE_NAME} ${KEY})
        message("${KEY} = ${VALUE}")
    endforeach()

    message(STATUS "")
endfunction()

if(DEFINED CMAKE_SCRIPT_MODE_FILE AND CMAKE_SCRIPT_MODE_FILE STREQUAL CMAKE_CURRENT_LIST_FILE)
    message(STATUS "Machi Test Start")
    machi_add_module(
        TARGET_NAME "target1"
        SOURCES a.cpp b.cpp
        MODULES module1 module2
        EXCLUDE_MODULES "module3"
        DEFINES DEFINE1 DEFINE2
    )
    message(STATUS "Machi get Modules info")
    machi_get_module_info("target1")

endif()
