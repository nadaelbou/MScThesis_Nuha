% ===== Load_FeData.m =====
% Build FeData structs with per-sensor, per-load fields.

% sampling rate
fs_common = 10240;

% ============================= HEALTHY ===================================
FeData_h.fs = fs_common;

% current (cur2) at all loads
FeData_h.cur2.Load_0   = CommonSensorStdState.Healthy.DOL.Load_0.cur2;
FeData_h.cur2.Load_50  = CommonSensorStdState.Healthy.DOL.Load_50.cur2;
FeData_h.cur2.Load_75  = CommonSensorStdState.Healthy.DOL.Load_75.cur2;
FeData_h.cur2.Load_100 = CommonSensorStdState.Healthy.DOL.Load_100.cur2;

% vibration (ax -> ac2) at all loads
FeData_h.ac2.Load_0    = CommonSensorStdState.Healthy.DOL.Load_0.ax;
FeData_h.ac2.Load_50   = CommonSensorStdState.Healthy.DOL.Load_50.ax;
FeData_h.ac2.Load_75   = CommonSensorStdState.Healthy.DOL.Load_75.ax;
FeData_h.ac2.Load_100  = CommonSensorStdState.Healthy.DOL.Load_100.ax;

% ============================ BEARING FAULT ==============================
FeData_bf.fs = fs_common;

% current (cur2) at all loads
FeData_bf.cur2.Load_0   = CommonSensorStdState.BearingFault.DOL.Load_0.cur2;
FeData_bf.cur2.Load_50  = CommonSensorStdState.BearingFault.DOL.Load_50.cur2;
FeData_bf.cur2.Load_75  = CommonSensorStdState.BearingFault.DOL.Load_75.cur2;
FeData_bf.cur2.Load_100 = CommonSensorStdState.BearingFault.DOL.Load_100.cur2;

% vibration (ax -> ac2) at all loads
FeData_bf.ac2.Load_0    = CommonSensorStdState.BearingFault.DOL.Load_0.ax;
FeData_bf.ac2.Load_50   = CommonSensorStdState.BearingFault.DOL.Load_50.ax;
FeData_bf.ac2.Load_75   = CommonSensorStdState.BearingFault.DOL.Load_75.ax;
FeData_bf.ac2.Load_100  = CommonSensorStdState.BearingFault.DOL.Load_100.ax;

% ======================= ECCENTRIC FAULT =================================
FeData_ef.fs = fs_common;

% current (cur2) at all loads
FeData_ef.cur2.Load_0   = CommonSensorStdState.EccentricFault.DOL.Load_0.cur2;
FeData_ef.cur2.Load_50  = CommonSensorStdState.EccentricFault.DOL.Load_50.cur2;
FeData_ef.cur2.Load_75  = CommonSensorStdState.EccentricFault.DOL.Load_75.cur2;
FeData_ef.cur2.Load_100 = CommonSensorStdState.EccentricFault.DOL.Load_100.cur2;

% vibration (ax -> ac2) at all loads
FeData_ef.ac2.Load_0    = CommonSensorStdState.EccentricFault.DOL.Load_0.ax;
FeData_ef.ac2.Load_50   = CommonSensorStdState.EccentricFault.DOL.Load_50.ax;
FeData_ef.ac2.Load_75   = CommonSensorStdState.EccentricFault.DOL.Load_75.ax;
FeData_ef.ac2.Load_100  = CommonSensorStdState.EccentricFault.DOL.Load_100.ax;