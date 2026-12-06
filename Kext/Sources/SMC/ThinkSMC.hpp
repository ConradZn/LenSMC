//  SPDX-License-Identifier: GPL-2.0-only
//
//  ThinkSMC.hpp
//  LenSMC
//
//  Created by Zhen on 8/30/20.
//  Copyright © 2020 Zhen. All rights reserved.
//

#ifndef ThinkSMC_hpp
#define ThinkSMC_hpp

#include "LenSMC.hpp"

class LenVPC;

class ThinkSMC : public LenSMC {
    typedef LenSMC super;
OSDeclareDefaultStructors(ThinkSMC)

    private : void addVSMCKey() APPLE_KEXT_OVERRIDE;
    void updateECVendor() APPLE_KEXT_OVERRIDE;

    bool dualFan{false};
    LenVPC *sensorProvider{nullptr};
    void getWMISensor(IOService *provider) APPLE_KEXT_OVERRIDE;
};

#endif /* ThinkSMC_hpp */
