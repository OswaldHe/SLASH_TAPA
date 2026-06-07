cmake_minimum_required(VERSION 3.20)

set(CFG_FILE "${CMAKE_CURRENT_LIST_DIR}/config.cfg")

function(parse_connectivity_config CFG OUT_KERNEL_NAME OUT_KERNEL_INSTANCES OUT_HBM_AXI_INTERFACES)
  if(NOT EXISTS "${CFG}")
    message(FATAL_ERROR "Connectivity config not found: ${CFG}")
  endif()

  file(STRINGS "${CFG}" _cfg_lines)

  set(_kernel_name "")
  set(_kernel_instances "")
  foreach(_raw_line IN LISTS _cfg_lines)
    string(REGEX REPLACE "#.*$" "" _line "${_raw_line}")
    string(STRIP "${_line}" _line)
    if(_line STREQUAL "")
      continue()
    endif()

    if(_line MATCHES "^nk[ \t]*=[ \t]*([^: \t]+):([0-9]+):([^: \t]+)$")
      if(NOT _kernel_name STREQUAL "" AND NOT _kernel_name STREQUAL "${CMAKE_MATCH_1}")
        message(FATAL_ERROR "Only one RTL kernel can be packaged per config: saw '${_kernel_name}' and '${CMAKE_MATCH_1}'")
      endif()
      set(_kernel_name "${CMAKE_MATCH_1}")
      string(REPLACE "." ";" _kernel_instances "${CMAKE_MATCH_3}")
    endif()
  endforeach()

  if(_kernel_name STREQUAL "")
    message(FATAL_ERROR "No nk=<kernel>:<count>:<instance> entry found in ${CFG}")
  endif()
  if(_kernel_instances STREQUAL "")
    message(FATAL_ERROR "No kernel instance names found in nk= entry in ${CFG}")
  endif()

  set(_hbm_axi_interfaces "")
  foreach(_raw_line IN LISTS _cfg_lines)
    string(REGEX REPLACE "#.*$" "" _line "${_raw_line}")
    string(STRIP "${_line}" _line)
    if(_line STREQUAL "")
      continue()
    endif()

    if(_line MATCHES "^sp[ \t]*=[ \t]*([^. \t]+)\\.([^: \t]+):([^ \t]+)$")
      set(_sp_instance "${CMAKE_MATCH_1}")
      set(_sp_iface "${CMAKE_MATCH_2}")
      set(_sp_target "${CMAKE_MATCH_3}")
      if(_sp_instance IN_LIST _kernel_instances AND _sp_target MATCHES "^HBM")
        list(APPEND _hbm_axi_interfaces "${_sp_iface}")
      endif()
    endif()
  endforeach()

  if(_hbm_axi_interfaces STREQUAL "")
    message(FATAL_ERROR "No HBM sp=<instance>.<axi_if>:HBM* entries found for kernel '${_kernel_name}' in ${CFG}")
  endif()
  list(REMOVE_DUPLICATES _hbm_axi_interfaces)

  set(${OUT_KERNEL_NAME} "${_kernel_name}" PARENT_SCOPE)
  set(${OUT_KERNEL_INSTANCES} "${_kernel_instances}" PARENT_SCOPE)
  set(${OUT_HBM_AXI_INTERFACES} "${_hbm_axi_interfaces}" PARENT_SCOPE)
endfunction()

parse_connectivity_config("${CFG_FILE}" RTL_KERNEL_NAME RTL_KERNEL_INSTANCES RTL_HBM_AXI_INTERFACES)
string(MAKE_C_IDENTIFIER "${RTL_KERNEL_NAME}" RTL_KERNEL_ID)
string(TOLOWER "${RTL_KERNEL_ID}" RTL_KERNEL_TARGET)

project("${RTL_KERNEL_TARGET}_rtl" LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

option(SLASH_USE_REPO "Build against the local repo tree instead of installed packages" OFF)
option(BUILD_HOST_APP "Build the VRT host application (requires VRT runtime)" ON)

if(SLASH_USE_REPO)
  get_filename_component(REPO_ROOT "${CMAKE_CURRENT_LIST_DIR}/../.." REALPATH)
  list(APPEND CMAKE_MODULE_PATH "${REPO_ROOT}/cmake")
  include(SlashTools)
  if(BUILD_HOST_APP)
    add_subdirectory(${REPO_ROOT}/vrt ${CMAKE_CURRENT_BINARY_DIR}/vrt)
    set(_VRT_LIBS vrt)
  endif()
else()
  find_package(SlashTools REQUIRED)
  if(BUILD_HOST_APP)
    find_package(vrt REQUIRED CONFIG)
    set(_VRT_LIBS vrt::vrt)
  endif()
endif()

message(STATUS "RTL kernel: ${RTL_KERNEL_NAME}")
message(STATUS "RTL kernel instances: ${RTL_KERNEL_INSTANCES}")
message(STATUS "HBM AXI interfaces: ${RTL_HBM_AXI_INTERFACES}")

# --- RTL kernel: package as Vivado IP ---
set(RTL_DIR "${CMAKE_CURRENT_SOURCE_DIR}/rtl")
set(IP_DIR "${CMAKE_CURRENT_SOURCE_DIR}/ip_repo/${RTL_KERNEL_TARGET}_1_0")
set(PACKAGE_TCL "${CMAKE_CURRENT_SOURCE_DIR}/scripts/package_ip.tcl")
set(COMPONENT_XML "${IP_DIR}/component.xml")

file(GLOB RTL_SOURCES CONFIGURE_DEPENDS
  "${RTL_DIR}/*.v"
  "${RTL_DIR}/*.sv"
  "${RTL_DIR}/*.vh"
  "${RTL_DIR}/*.svh")
file(GLOB PRIVATE_IP_XCI CONFIGURE_DEPENDS
  "${RTL_DIR}/*.xci"
  "${RTL_DIR}/*/*.xci")

add_custom_command(
  OUTPUT ${COMPONENT_XML}
  COMMAND vivado -mode batch -source ${PACKAGE_TCL} -tclargs ${CFG_FILE} ${IP_DIR}
  WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
  DEPENDS ${PACKAGE_TCL}
          ${CFG_FILE}
          ${RTL_SOURCES}
          ${PRIVATE_IP_XCI}
  COMMENT "Packaging ${RTL_KERNEL_NAME} RTL into IP-XACT (HBM AXI: ${RTL_HBM_AXI_INTERFACES})"
  VERBATIM
)

set(PACKAGE_TARGET "package_${RTL_KERNEL_TARGET}_ip")
add_custom_target(${PACKAGE_TARGET} DEPENDS ${COMPONENT_XML})

# --- vbin target ---
set(VBIN_TARGET "${RTL_KERNEL_TARGET}_hw")
add_vbin(TARGET ${VBIN_TARGET} PLATFORM "hw" CFG "${CFG_FILE}" KERNELS "${COMPONENT_XML}")
add_dependencies(${VBIN_TARGET} ${PACKAGE_TARGET})

# --- executable (optional: needs VRT runtime, only deployable on a SLASH host) ---
if(BUILD_HOST_APP)
  file(GLOB HOST_SOURCES CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/*.cpp")
  if(HOST_SOURCES)
    set(HOST_TARGET "${RTL_KERNEL_TARGET}_host")
    add_executable(${HOST_TARGET} ${HOST_SOURCES})
    target_include_directories(${HOST_TARGET} PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
    target_link_libraries(${HOST_TARGET} PRIVATE ${_VRT_LIBS})
  else()
    message(STATUS "BUILD_HOST_APP is ON but no host .cpp sources were found")
  endif()
endif()
