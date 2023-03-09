classdef SimulationEngine < matlab.System ...
    & matlab.system.mixin.FiniteSource ...
    & smms.internal.InternalAccess
  %% SIMULATIONENGINE
  
  
  
  %% PUBLIC PROPERTIES
  properties ( Nontunable )
    
    % Dynamics solver object
    Solver
    
    % Kinematic tree used in the engine
    Tree
    
    % Actuation object
    Actuation (1, 1) Actuation = Actuation()
    
    % Environment providing external forces
    Environment (1, 1) Environment = Environment()
    
    % Time span of integration
    TimeSpan (1, 2) double {mustBeFinite} = [ 0.0 , 1.0 ]
    
    % Step size of integration
    StepSize (1, 1) double {mustBePositive,mustBeFinite} = 50 * 1e-3
    
    % Simulation progress object
    Progress (1, 1) SimulationProgress = SimpleSimulationProgress()
    
    % Initial states of simulation
    Q0
    Q0dot
    Q0ddot
    
  end
  
  
  
  %% SMMS INTERNAL PROPERTIES
  properties ( Access = {?smms.internal.InternalAccess} )
    
    % Number of time steps to perform
    MaxTimeStep
    
    % Current time step
    CurrentIndex
    
    % Flag whether forward-in-time solver requests to stop simulation or not
    SolverStop (1, 1) logical = false
    
    % Size of data chunks to append to Q, QDOT, QDDOT when data limit is reached
    ChunkSize (1, 1) double
    
    % Array of times per time integration step
    Timers_
    
    % Cell array of statistics per time step as provided by the underlying
    % solver object
    Statistics_
    
    % Results from integration
    Time_
    Q_
    Qdot_
    Qddot_
    ExternalForces_
    ActuationForces_
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = SimulationEngine(varargin)
      %% SIMULATIONENGINE
      
      
      % Set default actuation and environment objects
      obj.Actuation   = Actuation();
      obj.Environment = Environment();
      obj.Progress    = SimpleSimulationProgress();
      
      setProperties(obj, nargin, varargin{:});
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Actuation(obj, v)
      %% SET.ACTUATION
      
      
      if isa(obj.Actuation, 'smms.mixin.Parentable')
        parent(obj.Actuation, []);
      end
      
      if isa(v, 'smms.mixin.Parentable')
      	parent(v, obj);
      end
      
      obj.Actuation = v;
      
    end
    
    
    function set.Progress(obj, v)
      %% SET.PROGRESS
      
      
      if isa(obj.Progress, 'smms.mixin.Parentable')
        parent(obj.Progress, []);
      end
      
      if isa(v, 'smms.mixin.Parentable')
        parent(v, obj);
      end
      
      obj.Progress = v;
      
    end
    
    
    function set.Environment(obj, v)
      %% SET.ENVIRONMENT
      
      
      if isa(obj.Environment, 'smms.mixin.Parentable')
        parent(obj.Environment, []);
      end
      
      if isa(v, 'smms.mixin.Parentable')
      	parent(v, obj);
      end
      
      obj.Environment = v;
      
    end
    
    
    function set.Solver(obj, v)
      %% SET.SOLVER
      
      
      validateattributes(v, {'Solver'}, {'nonempty'}, 'set.Solver', 'Solver');
      
      if isa(obj.Solver, 'smms.mixin.Parentable')
        parent(obj.Solver, []);
      end
      
      if isa(v, 'smms.mixin.Parentable')
      	parent(v, obj);
      end
      
      obj.Solver = v;
      
    end
    
    
    function set.TimeSpan(obj, v)
      %% SET.TIMESPAN
      
      
      validateattributes(v, {'numeric'}, {'increasing'}, 'set.TimeSpan', 'TimeSpan');
      
      obj.TimeSpan = reshape(v, 1, []);
      
    end
    
    
    function set.Tree(obj, v)
      %% SET.TREE
      
      
      validateattributes(v, {'SMMS'}, {'nonempty'}, 'set.Tree', 'Tree');
      
      obj.Tree = v;
      
    end
    
  end
  
  
  
  %% ENGINE METHODS
  methods ( Sealed )
    
    function [t, q, qdot, qddot, fext, qad] = result(obj)
      %% RESULT
      
      
      narginchk(1, 1);
      
      % [T, Q] = RESULT(___)
      % [T, Q, QDOT] = RESULT(___)
      % [T, Q, QDOT, QDDOT] = RESULT(___)
      % [T, Q, QDOT, QDDOT, FEXT] = RESULT(___)
      % [T, Q, QDOT, QDDOT, FEXT, QAD] = RESULT(___)
      nargoutchk(2, 6);
      
      % Get counter of current value
      mend = output(obj.CurrentIndex);
      
      % [T, Q] = RESULT(___)
      % [T, Q, ___] = RESULT(___)
      t = obj.Time_(:,1:mend);
      q = obj.Q_(:,1:mend);
      
      % [T, Q, QDOT] = RESULT(___)
      % [T, Q, QDOT, ___] = RESULT(___)
      if nargout > 2
        qdot = obj.Qdot_(:,1:mend);
      end
      
      % [T, Q, QDOT, QDDOT] = RESULT(___)
      % [T, Q, QDOT, QDDOT, ___] = RESULT(___)
      if nargout > 3
        qddot = obj.Qddot_(:,1:mend);
      end
      
      % [T, Q, QDOT, QDDOT, FEXT] = RESULT(___)
      % [T, Q, QDOT, QDDOT, FEXT, ___] = RESULT(___)
      if nargout > 4
        fext = obj.ExternalForces_(:,:,1:mend);
      end
      
      % [T, Q, QDOT, QDDOT, FEXT, QAD] = RESULT(___)
      if nargout > 5
        qad = obj.ActuationForces_(:,1:mend);
      end
      
    end
    
    
    function s = statistics(obj)
      %% STATISTICS
      
      
      s = cat(2, obj.Statistics_{1:output(obj.CurrentIndex)});
      
    end
    
    
    function t = currentTime(obj)
      %% CURRENTTIME
      
      
      t = ( output(obj.CurrentIndex) - 1 ) * obj.StepSize;
      
    end
    
    
    function t = stepTimes(obj)
      %% STEPTIMES
      
      
      t = obj.Timers_(:,1:min(output(obj.CurrentIndex), obj.MaxTimeStep));
      
    end
    
    
    function t = totalTime(obj)
      %% TOTALTIME
      
      
      t = sum(stepTimes(obj));
      
    end
    
    
    function [t, q, qdot, qddot, fext] = simulate(obj, rbt, q0, qdot0, qddot0)
      %% SIMULATE
      
      
      obj.Tree   = rbt;
      obj.Q0     = q0;
      obj.Q0dot  = qdot0;
      obj.Q0ddot = qddot0;
      
      % Initialize engine
      obj.Tree   = rbt;
      
      % Simulate
      while ~isDone(obj)
        step(obj);
      end

      % Get results from simulation engine
      [t, q, qdot, qddot, fext] = result(obj);
      
    end
    
  end
  
  
  %% CONCRETE METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      % Calculate total number of states
      obj.MaxTimeStep = max(1, ceil(diff(obj.TimeSpan) ./ obj.StepSize));
      obj.ChunkSize   = min(obj.MaxTimeStep, floor(2^11 / obj.Tree.VelocityNumber));
      
      if isempty(obj.Q0)
        obj.Q0 = configurationHome(obj.Tree);
      end
      
      if isempty(obj.Q0dot)
        obj.Q0dot = zeros(obj.Tree.VelocityNumber, 1);
      end
      
      if isempty(obj.Q0ddot)
        obj.Q0ddot = 0 .* obj.Q0dot;
      end
      
      obj.CurrentIndex = Counter('Start', 1, 'MaxValue', obj.MaxTimeStep + 1);
      
      % Also set up composite objects
      setup(obj.Progress);
      setup(obj.Tree);
      setup(obj.Solver);
      setup(obj.Environment);
      setup(obj.Actuation);
      
    end
    
    
    function resetImpl(obj)
      %% RESETIMPL
      
      
      % First, reset all composite objects
      reset(obj.Progress);
      reset(obj.Tree);
      reset(obj.Solver);
      reset(obj.Environment);
      reset(obj.Actuation);
      
      % Local variables for quicker use
      chunk = obj.ChunkSize;
      
      % Set time stepping information
      reset(obj.CurrentIndex);
      cnt = output(obj.CurrentIndex);
      
      % Set Solver flag
      obj.SolverStop = false;
      
      % Get initial values
      u0     = obj.Q0;
      u0dot  = obj.Q0dot;
      u0ddot = obj.Q0ddot;
      t0 = obj.TimeSpan(1);
      fext0 = step(obj.Environment, t0, u0, u0dot);
      qad0  = step(obj.Actuation, t0, u0, u0dot);
      
      % Initialize state arrays to the a reasonable data size
      obj.Time_  = NaN(1, chunk);
      obj.Q_     = zeros(numel(u0)    , chunk, 'like', u0);
      obj.Qdot_  = zeros(numel(u0dot) , chunk, 'like', u0dot);
      obj.Qddot_ = zeros(numel(u0ddot), chunk, 'like', u0ddot);
      obj.ExternalForces_  = zeros([size(fext0), chunk], 'like', fext0);
      obj.ActuationForces_ = zeros([numel(qad0), chunk], 'like', qad0);
      
      % Initialize statistics array
      obj.Timers_     = NaN(1, chunk);
      obj.Statistics_ = cell(1, chunk);
      
      % And set initial values
      obj.Time_(cnt)    = t0;
      obj.Q_(:,cnt)     = u0;
      obj.Qdot_(:,cnt)  = u0dot;
      obj.Qddot_(:,cnt) = u0ddot;
      obj.ExternalForces_(:,:,cnt) = fext0;
      obj.ActuationForces_(:,cnt) = qad0;
      
    end
    
    
    function releaseImpl(obj)
      %% RELEASEIMPL
      
      
      % Release composite objects
      release(obj.Tree);
      release(obj.Solver);
      release(obj.Actuation);
      release(obj.Environment);
      release(obj.Progress);
      
    end
    
    
    function updateImpl(obj)
      %% STEPIMPL
      
      
      % Current time index and current time
      cnt = output(obj.CurrentIndex);
      cntn = cnt + 1;
      
      % Get current system state
      q     = obj.Q_(:,cnt);
      qdot  = obj.Qdot_(:,cnt);
      qddot = obj.Qddot_(:,cnt);
      
      % Current time
      t = obj.Time_(cnt) + obj.StepSize;
      
      % Increase buffer if needed
      if size(obj.Q_, 2) <= cnt
        padStorage(obj);
      end
      
      % Start timer
      tstart = tic();
      
      % Calculate external forces and internal actuation
      fext = step(obj.Environment, t, q, qdot);
      Qad  = step(obj.Actuation, t, q, qdot);
      
      % Step the engine with the configured time step size
      [ ...
          obj.SolverStop ...
        , obj.Q_(:,cntn), obj.Qdot_(:,cntn), obj.Qddot_(:,cntn) ...
      ] = step(obj.Solver, q, qdot, qddot, fext, Qad);
      
      obj.Time_(cntn) = t;
      obj.ExternalForces_(:,:,cnt) = fext;
      obj.ActuationForces_(:,cnt) = Qad;
      
      % Stop timer
      elt = toc(tstart);
      
      % Store additional time-step related data
      obj.Timers_(cnt)     = elt;
      obj.Statistics_{cnt} = statistics(obj.Solver);
      
      % Step the progress block
      step(obj.Progress);
      
      % Finally, advance step counter after doing a time step
      step(obj.CurrentIndex);
      
    end
    
    
    function [t, q, qdot, qddot, fext, qad] = outputImpl(obj)
      %% OUTPUTIMPL
      
      
      narginchk(1, 1);
      
      % OUTPUT(___)
      % [T, Q] = OUTPUT(___)
      % [T, Q, QDOT] = OUTPUT(___)
      % [T, Q, QDOT, QDDOT] = OUTPUT(___)
      % [T, Q, QDOT, QDDOT, FEXT] = OUTPUT(___)
      % [T, Q, QDOT, QDDOT, FEXT, QAD] = OUTPUT(___)
      nargoutchk(0, 6);
      
      % OUTPUT(___)
      if nargout == 0
        return
      end
      
      % Get counter of current value
      cnt = output(obj.CurrentIndex);
      
      % [T, Q] = OUTPUT(___)
      % OUTPUT();
      t = obj.Time_(:,cnt);
      
      % [T, Q] = OUTPUT(___)
      if nargout > 1
        q = obj.Q_(:,cnt);
      end
      
      % [T, Q, QDOT, ___] = OUTPUT(___)
      if nargout > 2
        qdot = obj.Qdot_(:,cnt);
      end
      
      % [T, Q, QDOT, QDDOT, ___] = OUTPUT(___)
      if nargout > 3
        qddot = obj.Qddot_(:,cnt);
      end
      
      % [T, Q, QDOT, QDDOT, FEXT, ___] = OUTPUT(___)
      if nargout > 4
        fext = obj.ExternalForces_(:,:,cnt);
      end
      
      % [T, Q, QDOT, QDDOT, FEXT, QAD] = OUTPUT(___)
      if nargout > 5
        qad = obj.ActuationForces_(:,cnt);
      end
      
    end
    
    
    function f = isDoneImpl(obj)
      %% ISDONEIMPL
      
      
      f = isDone(obj.CurrentIndex) || obj.SolverStop == true;
      
    end
    
    
    function padStorage(obj)
      %% PADSTORAGE
      
      
      % Number of ...
      nb = obj.Tree.NumBody;
      np = obj.Tree.PositionNumber;
      nv = obj.Tree.VelocityNumber;
      nc = obj.ChunkSize;
      
      % Increase time and state
      obj.Time_  = cat(2, obj.Time_ , NaN(1, nc)   );
      obj.Q_     = cat(2, obj.Q_    , zeros(np, nc));
      obj.Qdot_  = cat(2, obj.Qdot_ , zeros(nv, nc));
      obj.Qddot_ = cat(2, obj.Qddot_, zeros(nv, nc));
      
      % External and internal forces
      obj.ExternalForces_  = cat(3, obj.ExternalForces_ , zeros(6, nb, nc));
      obj.ActuationForces_ = cat(2, obj.ActuationForces_, zeros(nv, nc)   );
      
      % Statistics
      obj.Timers_     = cat(2, obj.Timers_    , NaN(1, nc) );
      obj.Statistics_ = cat(2, obj.Statistics_, cell(1, nc));
      
    end
    
  end
  
end
