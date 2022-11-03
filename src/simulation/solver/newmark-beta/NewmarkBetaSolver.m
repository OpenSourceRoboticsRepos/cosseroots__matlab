classdef NewmarkBetaSolver < ImplicitSolver
  %% NEWMARKBETASOLVER
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Object to use for predicting/correcting in the Newmark-Beta update
    PredictorCorrector (1, 1) PredictorCorrector = SO3R3PredictorCorrector()
    
    % Newmark-Beta parameters
    Beta          (1, 1) double {mustBePositive,mustBeFinite} = 1 / 6
    Gamma         (1, 1) double {mustBePositive,mustBeFinite} = 1 / 2
    MaxIterations (1, 1) double {mustBePositive,mustBeFinite} = 10
    
    % Tolerances for stopping
    FunctionTolerance (1, 1) double {mustBePositive,mustBeFinite} = 1e-6
    StepTolerance     (1, 1) double {mustBePositive,mustBeFinite} = 1e-6
    
  end
  
  
  
  %% INTERNAL STATISTICS METHODS
  properties ( GetAccess = {?smms.internal.InternalAccess}, SetAccess = protected )
    
    % Keys of the statistics we capture
    StatisticsKeys = { 'Iterations', 'Flag' , 'Residual' };
    
    % Statistics
    Statistics = cell(1, 3);
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.PredictorCorrector(obj, v)
      %% SET.PREDICTORCORRECTOR
      
      
      validateattributes(v, {'PredictorCorrector'}, {'nonempty'});
      
      % Set parent of predictor/corrector to this object
      v.Parent               = obj;
      % And assign object locally
      obj.PredictorCorrector = v;
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods ( Sealed )
    
    function s = statistics(obj)
      %% STATISTICS
      
      
      s = obj.Statistics;
      
    end
    
  end
  
  
  
  %% CONCRETE INTERNAL METHODS
  methods ( Access = protected )
    
    function setupImpl(obj, varargin)
      %% SETUPIMPL
      
      
      setupImpl@ImplicitSolver(obj, varargin{:});
      
      % Set up the predictor-corrector object
      setup(obj.PredictorCorrector);
      
    end
    
    
    function resetImpl(obj)
      %% RESETIMPL
      
      
      obj.Statistics = cell(1, 3);
      
      resetImpl@ImplicitSolver(obj);
      
      reset(obj.PredictorCorrector);
      
    end
    
    
    function [un, udotn, uddotn] = stepImpl(obj, u, udot, uddot, Fext)
      %% TIMESTEMPIMPL
      
      
      % Variables of Newton-Raphson solver
      iteration = uint32(0);
      
      % Predict solutions at next time step
      [un_k, udotn_k, uddotn_k] = predict(obj.PredictorCorrector, u, udot, uddot);
      
      % Increment of Newmark-Beta step
      inc_k = 0 .* uddot;
      
      % Flag why solver has stopped moving
      flag = [];
      
      % This is MATLAB's version of a do-while loop...
      while true
        % First, solve the residual for the predicted state
        [fval, jac] = timestepResidual(obj, un_k, udotn_k, uddotn_k, inc_k, Fext);
        
        % Calculate step size from residual value and Jacobian
        inc_k = -lsqminnorm(jac, fval);
        
        % Check if a root has been found
        [converged, flag] = isConverged(obj, iteration, fval, inc_k, jac);
        
        % If the system has converged, we break out of this loop
        if converged
          break;
          
        end
        
        % If we get here, we haven't converged so we need to do a Newton-Raphson
        % step which we do using the Predictor-Corrector's `correct` function
        [un_k, udotn_k, uddotn_k] = correct(obj.PredictorCorrector, un_k, udotn_k, uddotn_k, inc_k);
        
        % Increase iteration counter
        iteration = iteration + 1;
        
      end
      
      % And return the newly calculated value
      un     = un_k;
      udotn  = udotn_k;
      uddotn = uddotn_k;
      
      setStatistics(obj, iteration, flag, fval);
      
    end
    
    
    function setStatistics(obj, iter, flag, residual)
      %% SETSTATISTICS
      
      
      obj.Statistics = { iter , flag , residual };
      
    end
    
    
    function [tf, flag] = isConverged(obj, kiter, res, stp, ~)
      %% ISCONVERGED
      
      

      % True/false flag
      tf = false;
      % Flag why converged
      flag = [];
      
      % Residual too small
      if norm(res, Inf) <= obj.FunctionTolerance
        tf = true;
        flag = 1;
        
      % Step size too small
      elseif norm(stp, Inf) <= obj.StepTolerance
        tf = true;
        flag = 2;
        
      % Number of iterations exceeded
      elseif kiter >= obj.MaxIterations
        tf = true;
        flag = 3;
        
      end
      
    end
    
    
    function [fval, jac] = timestepResidual(obj, q, qdot, qddot, incu, Fext)
      %% TIMESTEPRESIDUAL
      
      
      
      nargoutchk(1, 2);
      
      % Calculate tangent increments
      [vq, vqdot, vqddot] = variation(obj, q, qdot, qddot, incu);
      
      % Evaluate inverse dynamics of kinematic tree
      [idm, vidm] = tangentInverseDynamics(obj.Simulator.Tree, q, qdot, qddot, Fext, vq, vqdot, vqddot);
      
      % Evaluation actuation of system
      [act, vact] = tangentJointActuation(obj.Simulator.Environment, q, qdot, qddot, vq, vqdot, vqddot);
      
      % Build residual and jacobian
      fval =  idm -  act;
      jac  = vidm - vact;
      
    end
    
    
    function [vq, vqdot, vqddot] = variation(obj, q, qdot, qddot, incu)
      %% VARIATION Calculate variation from tangent increment
      
      
      % Number of variations
      nv = obj.Simulator.Tree.VelocityNumber;
      
      b = obj.Beta;
      g = obj.Gamma;
      h = obj.Simulator.StepSize;
      
      bh  = b * h;
      bhh = bh * h;
      
      % By default, all variations are unit variations
      vq     = eye(nv, nv);
      vqdot  = vq * g / bh;
      vqddot = vq     / bhh;
      
      % If tree is a floating base, we need to calculate the correct variation
      % of an SE(3) = SO(3) x IR(3) state
      if obj.Simulator.Tree.FloatingBase
        % Get kinematic state of floating base
        T      = tpar2tform(q(1:7));
        eta    = qdot(1:6);
        etadot = qddot(1:6);
        
        % And calculate the Jacobian of the variation
        [vq(1:6,1:6), vqdot(1:6,1:6), vqddot(1:6,1:6)] = jacobian_SO3xR32SE3(T, eta, etadot, incu(1:6), g / bh, 1 / bhh);
        
      end
      
    end
    
  end
  
end
