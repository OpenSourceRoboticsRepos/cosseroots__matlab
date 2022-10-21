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
    
    
    
    function [up, udotp, uddotp] = predict(obj, u, udot, uddot)
      %% PREDICT
      
      
      
      [up, udotp, uddotp] = predict(obj.predict
      
      % Special handling of a floating-base tree
      if obj.Tree.IsFloating
        [up, udotp, uddotp] = predictSO3R3xRn(obj, u, udot, uddot);
        
      % Regular handling of fixed-base tree
      else
        [up, udotp, uddotp] = predictRn(obj, u, udot, uddot);
        
      end
      
    end
    
    
    function [un, udotn, uddotn] = correct(obj, u, udot, uddot, inc)
      %% CORRECT
      
      
      
      % Special handling of a floating-base tree
      if obj.Tree.IsFloating
        [un, udotn, uddotn] = correctSO3R3xRn(obj, u, udot, uddot, inc);
        
      % Regular handling of fixed-base tree
      else
        [un, udotn, uddotn] = correctRn(obj, u, udot, uddot, inc);
        
      end
      
    end
    
    
    function [unp, udotnp, uddotnp] = predictSO3R3xRn(obj, u, udot, uddot)
      %% PREDICTSO3R3XRN
      
      
      
      % Split data into SO3xIR3 and IRn data
      so3_u     = hslice(u    , 1, 1:7);
      so3_udot  = hslice(udot , 1, 1:6);
      so3_uddot = hslice(uddot, 1, 1:6);
      
      rn_u      = hslice(u    , 1, 8:size(u, 1));
      rn_udot   = hslice(udot , 1, 7:size(udot, 1));
      rn_uddot  = hslice(uddot, 1, 7:size(uddot, 1));
      
      % Predict on SO(3)xIR(3)
      [so3_unp, so3_udotnp, so3_uddotnp] = predictSO3R3(obj, so3_u, so3_udot, so3_uddot);
      
      % Redict on standard IRn
      [rn_un, rn_udotn, rn_uddotn] = predictRn(obj, rn_u,rn_udot, rn_uddot);
      
      % And put everything back together
      unp     = cat(1, so3_unp    , rn_un);
      udotnp  = cat(1, so3_udotnp , rn_udotn);
      uddotnp = cat(1, so3_uddotnp, rn_uddotn);
      
    end
    
    
    function [unp, udotnp, uddotnp] = predictRn(obj, u, udot, uddot)
      %% PREDICTRN
      
      
      
      b = obj.Beta;
      g = obj.Gamma;
      h = obj.StepSize;
      
      % Assume next accelerations to be zero
      uddotnp = 0 .* uddot;
      
      % New velocities
      udotnp  =            udot +     h     * ( 1 - g )    * uddot;
      
      % New positions
      unp     = u    + h * udot + h * h / 2 * ( 1 - 2 * b) * uddot;
      
    end
    
    
    function [unp, udotnp, uddotnp] = predictSO3R3(obj, u, udot, uddot)
      %% PREDICTSO3R3
      
      
      
      % Get rotation and translation on SE3
      [R_p, r_p] = tpar2cart(u);
      
      % Split twists into linear and angular components
      O_p = twist2ang(udot);
      % V_p = twist2lin(udot);
      Odot_p = twist2ang(uddot);
      % Vdot_p = twist2lin(uddot);
      
      % With this formula and DOI:10.1002/nme.1620310103 we can do a simple correction
      % of the convected relative rotation and the associated angular velocities and
      % accelerations.
      [T_n, O_n, Odot_n] = predictRn(obj, [ 0.0 ; 0.0 ; 0.0 ], O_p, Odot_p, options);
      
      % Corrected rotation matrix and its associated quaternion
      Q_n  = rotm2quat(R_p * expSO3(T_n));
      
      % Convert body-frame velocities, accelerations into world-frame quantities
      [~, v_p, a_p] = SE32SO3xR3(u, udot, ueddot);
      
      % Corrected linear positions, velocities, and accelerations in world frame
      [r_n, v_n, a_n] = predictRn( ...
          obj ...
        , r_p ...
        , twist2lin(v_p) ...
        , twist2lin(a_p) ...
      );
      
      % Project coordinates from SO(3) x IR(3) into SE(3)
      [unp, udotnp, uddotnp] = SO3xR32SE3( ...
          tpar(Q_n, r_n) ...
        , cart2twist(O_n, v_n) ...
        , cart2twist(Odot_n, a_n) ...
      );
      
    end
    
    
    function [un, udotn, uddotn] = correctSO3R3xRn(obj, u, udot, uddot, inc)
      %% CORRECTSO3R3XRN
      
      
      
      % Split data into SO3xIR3 and IRn data
      so3_u     = hslice(u    , 1, 1:7);
      so3_udot  = hslice(udot , 1, 1:6);
      so3_uddot = hslice(uddot, 1, 1:6);
      
      rn_u      = hslice(u    , 1, 8:size(u, 1));
      rn_udot   = hslice(udot , 1, 7:size(udot, 1));
      rn_uddot  = hslice(uddot, 1, 7:size(uddot, 1));
      
      % Predict on SO(3)xIR(3)
      [so3_un, so3_udotn, so3_uddotn] = correctSO3R3(obj, so3_u, so3_udot, so3_uddot, inc);
      
      % Redict on standard IRn
      [rn_un, rn_udotn, rn_uddotn] = correctRn(obj, rn_u, rn_udot, rn_uddot, inc);
      
      % And put everything back together
      un     = cat(1, so3_un    , rn_un);
      udotn  = cat(1, so3_udotn , rn_udotn);
      uddotn = cat(1, so3_uddotn, rn_uddotn);
      
    end
    
    
    function [un, udotn, uddotn] = correctRn(obj, u, udot, uddot, inc)
      %% CORRECTRN
      
      
      
      % Extract parametrization of Newmark-Beta scheme from options structure
      b = obj.Beta;
      g = obj.Gamma;
      h = obj.StepSize;
      
      % Pre-calculate constants
      bhh = b * h * h;
      gh = g * h;
      
      % Corrected solutions: positions, velocities, and accelerations
      un     = u     +            inc;
      udotn  = udot  + gh / bhh * inc;
      uddotn = uddot +  1 / bhh * inc;
      
    end
    
    
    function [un, udotn, uddotn] = correctSO3R3(obj, u, udot, uddot, inc)
      %% CORRECTSO3R3
      
      
      
      % Split data at time step K
      [R_p, r_p] = tpar2cart(u);
      
      % Split twists into linear and angular components
      O_p = twist2ang(udot);
      % V_p = twist2lin(udot);
      Odot_p = twist2ang(uddot);
      % Vdot_p = twist2lin(uddot);
      
      % Split increment of twists into angular and linear increments
      [incT, incP] = unbundle(inc, 3, 3);
      
      % With this formula and DOI:10.1002/nme.1620310103 we can do a simple correction
      % of the convected relative rotation and the associated angular velocities and
      % accelerations.
      [T_n, O_n, Odot_n] = correctRn(obj, [ 0.0 ; 0.0 ; 0.0 ], O_p, Odot_p, incT);
      
      % Corrected rotation matrix and its associated quaternion
      Q_n  = rotm2quat(R_p * expSO3(T_n));
      
      % Convert body-frame velocities, accelerations into world-frame quantities
      [~, v_p, a_p] = SE32SO3xR3(gp, etap, etadotp);
      
      % Corrected linear positions, velocities, and accelerations in world frame
      [r_n, v_n, a_n] = correctRn( ...
          obj ...
        , r_p ...
        , twist2lin(v_p) ...
        , twist2lin(a_p) ...
        , incP ...
        , options ...
      );
      
      % Project coordinates from SO(3) x IR(3) into SE(3)
      [un, udotn, uddotn] = SO3xR32SE3( ...
          tpar(Q_n, r_n) ...
        , cart2twist(O_n, v_n) ...
        , cart2twist(Odot_n, a_n) ...
      );
      
    end
    
  end
  
end
