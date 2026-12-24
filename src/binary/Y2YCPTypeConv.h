/*---------------------------------------------------------------------\
|                                                                      |
|                      __   __    ____ _____ ____                      |
|                      \ \ / /_ _/ ___|_   _|___ \                     |
|                       \ V / _` \___ \ | |   __) |                    |
|                        | | (_| |___) || |  / __/                     |
|                        |_|\__,_|____/ |_| |_____|                    |
|                                                                      |
|                                                                      |
| ruby language support                              (C) Novell Inc.   |
\----------------------------------------------------------------------/

Author: Duncan Mac-Vicar <dmacvicar@suse.de>

This program is free software; you can redistribute it and/or
modify it under the terms of the GNU General Public License
as published by the Free Software Foundation; either version
2 of the License, or (at your option) any later version.

*/

#ifndef Y2YCPTYPECONV_H
#define Y2YCPTYPECONV_H

#include <ycp/YCPValue.h>
#include <ruby.h>

/**
 * Converts a YCPValue into a Ruby Value
 * Supports neested lists and maps using recursion.
 */
extern "C" VALUE
ycpvalue_2_rbvalue( YCPValue ycpval );

extern const rb_data_type_t y2_ref_type;
extern const rb_data_type_t y2_bb_type;
extern const rb_data_type_t y2_yc_type;
extern const rb_data_type_t y2_ext_type;

/**
 * Returns the C++ object wrapped in a Ruby object, raises TypeError if the value
 * is not of the given type.
 *
 * Use it instead of TypedData_Get_Struct, which compares the addresses of the
 * types. This file is linked into several shared objects and each of them has
 * its own copy of the types above, so the names have to be compared instead.
 */
void *
yrb_unwrap( VALUE value, const rb_data_type_t *type );

#endif
