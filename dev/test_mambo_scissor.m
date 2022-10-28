function test_mambo_scissor()
%% TEST_MAMBO_SCISSOR



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-27
% Changelog:
%   2022-10-27
%       * Initial release



%% Parse arguments

% Dimensions of scissor's arms
w = 1.0;
d = 0.2;
h = 0.2;
m = 1.0;

bodies = { ...
    robotics.body.Cuboid(m, w, d, h) ...
  , robotics.body.Cuboid(m, w, d, h) ...
};
joints = { ...
    robotics.joint.rigid.Free() ...
  , robotics.joint.rigid.RevoluteZ() ...
};
ktree = [ ...
    ktbranch('Parent', 0, 'Children', 2) ...
  , ktbranch('Parent', 1, 'Children', []) ...
];

rbt = robotics.model.Model('Body', bodies, 'Joint', joints, 'Tree', ktree);

options = nwmrkdefaults() * struct( ...
    'Beta'                      , 1 / 4 ...
  , 'Gamma'                     , 1 / 2 ...
  , 'StepSize'                  , 25 * 1e-3 ...
  , 'Mode'                      , 'position' ...
  , 'Method'                    , 'newtonraphson' ...
  , 'SpecifyObjectiveGradient'  , true ...
  , 'Display'                   , 'iter' ...
  , 'Algorithm'                 , 'levenberg-marquardt' ...
  , 'CorrectFcn'                , @cosseroots.ode.nwmrkcorrect ...
  , 'PredictFcn'                , @cosseroots.ode.nwmrkpredict ...
  , 'UseParallel'               , true ...
  , 'FunctionTolerance'         , 1e-9 ...
  , 'StepTolerance'             , 1e-9 ...
);



%% Algorithm

c0 = initialState(rbt);
q0     = state2pos(c0);
q0dot  = state2vel(c0);
q0ddot = state2acc(c0);
q0dot(1)   = deg2rad(-8);
q0dot(6+1) = deg2rad(10);

tspan = [ 0.0 , 10.0 ];

df = fullfile(fileparts(mfilename('fullpath')), sprintf('%s.txt', mfilename()));
delete(df);
diary(df);
tstart = tic();
[t, c, output] = mambo.simulate(rbt, tspan, JointState(q0, q0dot, q0ddot), options);
display(time2str(toc(tstart)));
diary(diaryfile());

q     = state2pos(c);
qdot  = state2vel(c);
qddot = state2acc(c);

hf = figure_(sprintf('%s: %s', 'MAMBO Scissor', 'Dynamics State Evolution'));
ht = tiledlayout(hf, 'flow');

hax = nexttile(ht);
angs = quat2axang(q(1:4,:));
angs = angs(1:3,:) .* angs(4,:);
plot(hax, t, angs);
title('$q(1:4)$', 'Interpreter', 'latex');

hax = nexttile(ht);
plot(hax, t, q(5:end,:));
title('$q(5:end)$', 'Interpreter', 'latex');

hax = nexttile(ht);
plot(hax, t, qdot);
title('$\dot{q}$', 'Interpreter', 'latex');

hax = nexttile(ht);
plot(hax, t, qddot);
title('$\ddot{q}$', 'Interpreter', 'latex');

hax = nexttile(ht);
% plot(hax, t(1:end-1), s.Iterations);
title('Number of iterations');

set(findobj(hf, 'Type', 'axes'), 'XLim', t([1,end]));
linkaxes(findobj(hf, 'Type', 'axes'), 'x');

drawnow();

hf = figure_(sprintf('%s: %s', 'MAMBO Scissor', 'Dynamics Animation'));
hax = axes(hf);
viz.beautify(hax);
viewdimetric(hax);
hax.XAxis.Limits = [ -rbt.NBodies , +rbt.NBodies ];
hax.YAxis.Limits = [ -rbt.NBodies , +rbt.NBodies ];
hax.ZAxis.Limits = [ -rbt.NBodies , +rbt.NBodies ];
hax.NextPlot = 'add';

animate(rbt, hax, t, c);


end


function hf = figure_(name, varargin)
%% FIGURE_


hf = findobj('Name', name, 'Type', 'figure');
if isempty(hf)
  hf = figure('Name', name, varargin{:});
end

clf(hf);
figure(hf);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
