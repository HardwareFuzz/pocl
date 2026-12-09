/* OpenCL built-in library: nan()

   Copyright (c) 2011 Erik Schnetter <eschnetter@perimeterinstitute.ca>
                      Perimeter Institute for Theoretical Physics
   
   Permission is hereby granted, free of charge, to any person obtaining a copy
   of this software and associated documentation files (the "Software"), to deal
   in the Software without restriction, including without limitation the rights
   to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
   copies of the Software, and to permit persons to whom the Software is
   furnished to do so, subject to the following conditions:
   
   The above copyright notice and this permission notice shall be included in
   all copies or substantial portions of the Software.
   
   THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
   IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
   FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
   AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
   LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
   OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
   THE SOFTWARE.
*/

#define USING_ASTYPE_HELPERS

#include "templates.h"

/* Fall-back implementation which ignores the nancode */
// DEFINE_EXPR_V_U(nan, (vtype)NAN)

DEFINE_EXPR_V_U(nan,
                ({
                  utype nancode = a;
                  // number of bits in the mantissa
                  sutype mant_dig =
                    TYPED_CONST(sutype,
                                HALF_MANT_DIG, FLT_MANT_DIG, DBL_MANT_DIG) - 1;
                  // mask for the mantissa (use sutype to avoid 32-bit shift overflow for double)
                  sutype nan_mant_mask = ((sutype)1 << mant_dig) - 1;
                  // quiet-NaN bit is the MSB of the trailing significand (IEEE 754-2008)
                  sutype qnan_bit = (sutype)1 << (mant_dig - 1);
                  // mask out bits that can't be stored in the mantissa and set the qNaN bit
                  nancode = (nancode & nan_mant_mask) | qnan_bit;
                  // create the exponent
                  sutype nan_exp =
                    TYPED_CONST(sutype,
                                HALF_MAX_EXP - HALF_MIN_EXP,
                                FLT_MAX_EXP - FLT_MIN_EXP,
                                DBL_MAX_EXP - DBL_MIN_EXP) + 2;
                  nan_exp <<= mant_dig;
                  // combine exponent and nancode
                  utype val = nan_exp | nancode;
                  _cl_nan_as_vtype(val);
                }))
