classdef NewmarkBetaSolver < ImplicitSolver
  %% NEWMARKBETASOLVER
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    PredictorCorrector (1, 1) PredictorCorrector = SO3R3PredictorCorrector()
    
  end
  
  
  
  methods ( Access = protected )
    
    function [un, udotn, uddotn] = stepImpl(obj, u, udot, uddot, fext)
      %% STEPIMPL
      
      
      
      % Variables of Newton-Raphson solver
      converged = false;
      iteration = -1;
      
      % Predict solutions at next time step
      [un, udotn, uddotn] = predict(obj.PredictorCorrector, u, udot, uddot);
      % First step is zero
      inck = 0 .* uddotn;
      
      % Start a timer
      tstart = tic();
      
      % As long as Newton-Raphson has not converged
      while ~isConverged(obj, iteration, [], inck, [])
        % Increase loop counter
        iteration = iteration + 1;
        
        % Calculate corrected solutions i.e., take into account the step of the
        % previous Newton-Raphson loop
        [u_nk, udot_nk, uddot_nk] = correct(obj.PredictorCorrector, un, udotn, uddotn, inck);
        
        % Solve residual and Jacobian for the new estimate
        [fval, jac] = solveResidual(obj, u_nk, udot_nk, uddot_nk, fext);
        
        % Calculate step of residual
        inck = -lsqminnorm(jac, fval);
        
        % Newton shift candidate to current value
        un     = u_nk;
        udotn  = udot_nk;
        uddotn = uddot_nk;
        
      end
      
      elt = toc(tstart);
      
    end
    
  end
  
end
