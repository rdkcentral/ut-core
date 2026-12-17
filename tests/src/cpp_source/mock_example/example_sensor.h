/*
 * Copyright 2026 RDK Management
 * SPDX-License-Identifier: Apache-2.0
 */

#ifndef EXAMPLE_SENSOR_H
#define EXAMPLE_SENSOR_H

class ISensor
{
public:
    virtual ~ISensor() = default;
    virtual int read(const char *name) = 0;
    virtual bool calibrate(int channel, int value) = 0;
    virtual void reset() = 0;
};

#endif
