function test_nwmrkpredict_s03r3()
%% TEST_NWMRKPREDICT_S03R3



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-03
% Changelog:
%   2022-03-03
%       * Initial release



%% Parse arguments

% TEST_NWMRKPREDICT_S03R3()
narginchk(0, 0);

% TEST_NWMRKPREDICT_S03R3(___)
nargoutchk(0, 0);



%% Algorithm

options = nwmrkdefaults();

Q = quatrand();
r = rand(3, 1) - 0.5;
eta    = rand(6, 1) - 0.5;
etadot = rand(6, 1) - 0.5;
g = htp(Q, r);

[gpc, etapc, etadotpc] = nwmrkpredict_so3r3(g, eta, etadot, options);
Qpc = htp2quat(gpc);
rpc = htp2trans(gpc);
[Qpg, rpg, etapg, etadotpg] = imta(Q, r, eta, etadot, options);

assert(allisclose(etadotpc, etadotpg));
assert(allisclose(etapc, etapg));
assert(allisclose(rpc, rpg));
assert(quatisclose(Qpc, Qpg, 0.1 * 1e-6));


end



function [Qp, rp, etap, etadotp] = imta(Q, r, eta, etadot, options)
%% IMTA
%
% [QP, RP, ETAP, ETADOTP] = IMTA(Q, R, ETA, ETADOT, OPTIONS)



% Extract parametrization of Newmark-Beta scheme from options structure
b = odeget(options, 'Beta',     1 / 6,    'fast');
g = odeget(options, 'Gamma',    1 / 2,    'fast');
h = odeget(options, 'StepSize', 5 * 1e-3, 'fast');
h2 = h * h;

Beta = b;
Gamma = g;
a = Gamma / ( Beta * h );
b = 1 / ( Beta * h ^ 2 );

it_t = 1;

q_0 = Q;
r_0 = r;
eta_0     = eta;
eta_dot_0 = etadot;

q_0_n = q_0(:,it_t);
r_0_n = r_0(:,it_t);
eta_0_n     = eta_0(:,it_t);
eta_dot_0_n = eta_dot_0(:,it_t);

% [R_0_n] = quaternion_to_matrice(q_0_n);
R_0_n = quat2rotm(q_0_n);

Omega_np1_k     = eta_0_n([1,2,3]);
Omega_dot_np1_k = eta_dot_0_n([1,2,3]);

Theta_k         = h * Omega_np1_k + ( 1 / 2 - Beta ) * h2 * Omega_dot_np1_k;
Omega_np1_k     = a * Theta_k + ( Beta - Gamma ) / Beta * Omega_np1_k + h * ( 2 * Beta - Gamma ) / ( 2 * Beta ) * Omega_dot_np1_k;
Omega_dot_np1_k = zeros(3,1);

R_0_np1_k = R_0_n * expSO3(Theta_k);
q_0_np1_k = rotm2quat(R_0_np1_k);

v_np1_k     = R_0_n * eta_0_n([4,5,6]);
v_dot_np1_k = R_0_n * ( eta_dot_0_n([4,5,6]) + vec2skew(eta_0_n([1,2,3])) * eta_0_n([4,5,6]) );

r_0_np1_k   = r_0_n + h * v_np1_k + ( 1 / 2 - Beta ) * h2 * v_dot_np1_k;
v_np1_k     = v_np1_k + ( 1 - Gamma ) * h * v_dot_np1_k;
v_dot_np1_k = zeros(3,1);

Rt_0_np1_k  = transpose(R_0_np1_k);
V_np1_k     = Rt_0_np1_k * v_np1_k;
V_dot_np1_k = Rt_0_np1_k * v_dot_np1_k - vec2skew(Omega_np1_k) * V_np1_k;

eta_0_np1_k     = [ Omega_np1_k ;     V_np1_k ];
eta_dot_0_np1_k = [ Omega_dot_np1_k ; V_dot_np1_k ];

Qp = q_0_np1_k;
rp = r_0_np1_k;
etap    = eta_0_np1_k;
etadotp = eta_dot_0_np1_k;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
