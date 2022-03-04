function test_nwmrkcorrect_s03r3()
%% TEST_NWMRKCORRECT_S03R3



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-03
% Changelog:
%   2022-03-03
%       * Initial release



%% Parse arguments

% TEST_NWMRKCORRECT_S03R3()
narginchk(0, 0);

% TEST_NWMRKCORRECT_S03R3(___)
nargoutchk(0, 0);



%% Algorithm

options = nwmrkdefaults();

dx = 1e-3 * ( rand(6, 1) - 0.5 );
[du, duddot] = parse_dx(dx, options);

Q = quatrand();
r = rand(3, 1) - 0.5;
eta    = rand(6, 1) - 0.5;
etadot = rand(6, 1) - 0.5;
g = htp(Q, r);

[gcc, etacc, etadotcc] = nwmrkcorrect_so3r3( ...
    g ...       %
  , eta ...     %
  , etadot ...  %
  , duddot ...  % DU is assumed on the acceleration level
  , options ... %
);
[Qcg, rcg, etacg, etadotcg] = imta( ...
    Q, r ...    %
  , eta ...     %
  , etadot ...  %
  , du ...      % DU is assumed on the position level
  , options ... %
);

Qcc = htp2quat(gcc);
rcc = htp2trans(gcc);

assert(allisclose(etadotcc, etadotcg));
assert(allisclose(etacc, etacg));
assert(allisclose(rcc, rcg));
assert(quatisclose(Qcc, Qcg, 1e-7));


end


function [du, duddot] = parse_dx(dx, options)

b = odeget(options, 'Beta',     1 / 6,    'fast');
g = odeget(options, 'Gamma',    1 / 2,    'fast');
h = odeget(options, 'StepSize', 5 * 1e-3, 'fast');


du     = dx;
duddot = dx / b / h / h;

end



function [Qc, rc, etac, etadotc] = imta(Q, r, eta, etadot, du, options)
%% IMTA
%
% [QP, RP, ETAP, ETADOTP] = IMTA(Q, R, ETA, ETADOT, DU, OPTIONS)



% Extract parametrization of Newmark-Beta scheme from options structure
b = odeget(options, 'Beta',     1 / 6,    'fast');
g = odeget(options, 'Gamma',    1 / 2,    'fast');
h = odeget(options, 'StepSize', 5 * 1e-3, 'fast');
h2 = h * h;

Beta = b;
Gamma = g;
a = Gamma / ( Beta * h );
b = 1 / ( Beta * h ^ 2 );

Delta_q_k = du;


q_0_np1_k = Q;
r_0_np1_k = r;

eta_0_np1_k     = eta;
eta_dot_0_np1_k = etadot;

R_0_np1_k = quat2rotm(q_0_np1_k);
% R_0_n = quat2rotm(q_0_n);


Theta_np1_kp1 = tSO3(Delta_q_k([1,2,3])) * Delta_q_k([1,2,3]);
% Theta_np1_kp1 = Delta_q_k([1,2,3]);
dR_0_np1_k1   = expSO3(Theta_np1_kp1);
R_0_np1_kp1   = R_0_np1_k * dR_0_np1_k1;
Rt_0_np1_kp1  = transpose(R_0_np1_kp1);

v_np1_k     = R_0_np1_k * eta_0_np1_k([4,5,6]);
v_dot_np1_k = R_0_np1_k * ( eta_dot_0_np1_k([4,5,6]) + vec2skew(eta_0_np1_k([1,2,3])) * eta_0_np1_k([4,5,6]) );

Qc = rotm2quat(R_0_np1_kp1);

Omega_np1_k     = eta_0_np1_k([1,2,3]);
Omega_dot_np1_k = eta_dot_0_np1_k([1,2,3]);

Omega_np1_kp1     = Omega_np1_k     + a * Delta_q_k([1,2,3]);
Omega_dot_np1_kp1 = Omega_dot_np1_k + b * Delta_q_k([1,2,3]);

rc = r_0_np1_k + Delta_q_k(4:6);

v_np1_kp1     = v_np1_k     + a * Delta_q_k([4,5,6]);
v_dot_np1_kp1 = v_dot_np1_k + b * Delta_q_k([4,5,6]);

V_np1_kp1     = Rt_0_np1_kp1 * v_np1_kp1;
V_dot_np1_kp1 = Rt_0_np1_kp1 * v_dot_np1_kp1 - vec2skew(Omega_np1_kp1) * V_np1_kp1;

etac    = [ Omega_np1_kp1 ;     V_np1_kp1 ];
etadotc = [ Omega_dot_np1_kp1 ; V_dot_np1_kp1 ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
