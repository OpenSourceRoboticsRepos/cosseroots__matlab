classdef NewmarkBetaSolver < ImplicitSolver
  %% NEWMARKBETASOLVER
  
  
  
  properties
    
    PredictorCorrector (1, 1) PredictorCorrect
    
  end
  
  
  
  methods ( Access = protected )
    
    function [un, udotn, uddotn] = stepImpl(obj, u, udot, uddot, fext)
      %% STEPIMPL
      
      
      
      % Get function callbacks for prediction and correction functions
      fcn_correct = optsget(options, 'CorrectFcn', @nwmrkcorrect, 'fast');
      fcn_predict = optsget(options, 'PredictFcn', @nwmrkpredict, 'fast');
      
      % Variables of Newton-Raphson solver
      converged = false;
      iteration = -1;
      
      % Predict solutions at next time step
      [u_n, udot_n, uddot_n] = fcn_predict(u, udot, uddot, options);
      % First step is zero
      inck = 0 .* uddot_n;
      
      % Start a timer
      tstart = tic();
      
      % As long as Newton-Raphson has not converged
      while ~converged
        % Increase loop counter
        iteration = iteration + 1;
        
        % Calculate corrected solutions i.e., take into account the step of the
        % previous Newton-Raphson loop
        [u_nk, udot_nk, uddot_nk] = correct(obj, u_n, udot_n, uddot_n, inck);
        
        % Solve residual and Jacobian for the new estimate
        [fval, jac] = residual(obj, u_nk, udot_nk, uddot_nk);
        
        % Calculate step of residual
        inck = nwmrkincscale(-lsqminnorm(jac, fval), options);
        
        % Check if converged
        [converged, exitflag] = isConverged(obj, iteration, fval, inck, jac, options);
        
        % Newton shift candidate to current value
        u_n     = u_nk;
        udot_n  = udot_nk;
        uddot_n = uddot_nk;
        
      end
      
      elt = toc(tstart);
      
    end
    
  end
  
end
