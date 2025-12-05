%% Define Healthy Dataset at 100% Load (DOL)
%Data_h.ac0 = CommonSensorStdState.Healthy.DOL.Load_100.ver;                 % Vertical acceleration
%Data_h.ac1 = CommonSensorStdState.Healthy.DOL.Load_100.hor;                 % Horizontal acceleration
Data_h.ac2 = CommonSensorStdState.Healthy.DOL.Load_100.ax;                  % Axial acceleration
%Data_h.cur1 = CommonSensorStdState.Healthy.DOL.Load_100.cur1;               % Phase A current
Data_h.cur2 = CommonSensorStdState.Healthy.DOL.Load_100.cur2;               % Phase B current
%Data_h.cur3 = CommonSensorStdState.Healthy.DOL.Load_100.cur3;               % Phase C current
%Data_h.leakflux = CommonSensorStdState.Healthy.DOL.Load_100.leakflux;       % Leakage flux
%Data_h.airgflux = CommonSensorStdState.Healthy.DOL.Load_100.airgflux;       % Airgap flux
%Data_h.vol1 = CommonSensorStdState.Healthy.DOL.Load_100.vol1;               % Phase A voltage
%Data_h.vol2 = CommonSensorStdState.Healthy.DOL.Load_100.vol2;               % Phase B voltage
%Data_h.vol3 = CommonSensorStdState.Healthy.DOL.Load_100.vol3;               % Phase C voltage
Data_h.fs = fs_common;

%% Define Bearing Fault Dataset at 100% Load (DOL)
%Data_bf.ac0 = CommonSensorStdState.BearingFault.DOL.Load_100.ver;
%Data_bf.ac1 = CommonSensorStdState.BearingFault.DOL.Load_100.hor;
Data_bf.ac2 = CommonSensorStdState.BearingFault.DOL.Load_100.ax;
%Data_bf.cur1 = CommonSensorStdState.BearingFault.DOL.Load_100.cur1;
Data_bf.cur2 = CommonSensorStdState.BearingFault.DOL.Load_100.cur2;
%Data_bf.cur3 = CommonSensorStdState.BearingFault.DOL.Load_100.cur3;
%Data_bf.leakflux = CommonSensorStdState.BearingFault.DOL.Load_100.leakflux;
%Data_bf.airgflux = CommonSensorStdState.BearingFault.DOL.Load_100.airgflux;
%Data_bf.vol1 = CommonSensorStdState.BearingFault.DOL.Load_100.vol1;
%Data_bf.vol2 = CommonSensorStdState.BearingFault.DOL.Load_100.vol2;
%Data_bf.vol3 = CommonSensorStdState.BearingFault.DOL.Load_100.vol3;
Data_bf.fs = fs_common;

%% Define Eccentric Fault Dataset at 100% Load (DOL)
%Data_ef.ac0 = CommonSensorStdState.EccentricFault.DOL.Load_100.ver;
%Data_ef.ac1 = CommonSensorStdState.EccentricFault.DOL.Load_100.hor;
Data_ef.ac2 = CommonSensorStdState.EccentricFault.DOL.Load_100.ax;
%Data_ef.cur1 = CommonSensorStdState.EccentricFault.DOL.Load_100.cur1;
Data_ef.cur2 = CommonSensorStdState.EccentricFault.DOL.Load_100.cur2;
%Data_ef.cur3 = CommonSensorStdState.EccentricFault.DOL.Load_100.cur3;
%Data_ef.leakflux = CommonSensorStdState.EccentricFault.DOL.Load_100.leakflux;
%Data_ef.airgflux = CommonSensorStdState.EccentricFault.DOL.Load_100.airgflux;
%Data_ef.vol1 = CommonSensorStdState.EccentricFault.DOL.Load_100.vol1;
%Data_ef.vol2 = CommonSensorStdState.EccentricFault.DOL.Load_100.vol2;
%Data_ef.vol3 = CommonSensorStdState.EccentricFault.DOL.Load_100.vol3;
Data_ef.fs = fs_common;