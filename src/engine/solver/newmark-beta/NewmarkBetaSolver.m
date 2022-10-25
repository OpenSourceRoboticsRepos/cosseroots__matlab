classdef NewmarkBetaSolver < ImplicitSolver
  %% NEWMARKBETASOLVER
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Object to use for predicting/correcting in the Newmark-Beta update
    PredictorCorrector (1, 1) PredictorCorrector = SO3R3PredictorCorrector()
    
  end
  
  
  
  %% CONCRETE INTERNAL METHODS
  methods ( Access = protected )
    
    function [un, udotn, uddotn] = timestepImpl(obj, u, udot, uddot)
      %% NEXTSTATEIMPL
      
      
      % Variables of Newton-Raphson solver
      iteration = -1;
      
      % Predict solutions at next time step
      [un_k, udotn_k, uddotn_k] = predict(obj.PredictorCorrector, u, udot, uddot);
      
      % Flag why solver has stopped moving
      flag = [];
      
      % This is MATLAB's version of a do-while loop...
      while true
        % First, solve the residual for the predicted state
        [fval, jac] = residual(obj, un_k, udotn_k, uddotn_k);
        
        % Get the step size
        inck = -lsqminnorm(jac, fval);
        
        % Check if a root has been found
        [converged, flag] = isConverged(obj, iteration, fval, inck, jac);
        
        % If the system has converged, we break out of this loop
        if ~converged
          break;
          
        end
        
        % If we get here, we haven't converged so we need to do a Newton-Raphson
        % step which we do using the Predictor-Corrector's `correct` function
        [un_k, udotn_k, uddotn_k] = correct(obj.PredictorCorrector, un_k, udotn_k, uddotn_k, inck);
        
      end
      
      % And store the last calculated value as the function's output
      un     = un_k;
      udotn  = udotn_k;
      uddotn = uddotn_k;
      
    end
    
    
    function [tf, flag] = isConverged(obj, kiter, res, step, ~)
      %% ISCONVERGED
      
      

      % True/false flag
      tf = false;
      % Flag why converged
      flag = [];
      
      if isempty(res)
        res = Inf;
      end
      if isempty(step)
        step = Inf;
      end
      
      % Residual too small
      if norm(res, Inf) <= obj.FunctionTolerance
        tf = true;
        flag = 1;
        
      % Step size too small
      elseif ~isempty(step) ...
          && norm(step, Inf) <= obj.StepTolerance
        tf = true;
        flag = 2;
        
      % Number of iterations exceeded
      elseif kiter >= obj.MaxIterations
        tf = true;
        flag = 3;
        
      end
      
    end
    
    
    function [fval, jac] = residual(obj, u, udot, uddot)
      %% RESIDUAL
      
      
      
      
      
    end
    
  end
  
end
