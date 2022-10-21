classdef SO3R3PredictorCorrector < PredictorCorrector
  %% SO3R3PREDICTORCORRECTOR
  
  
  
  %% FINAL IMPLEMENTATION METHODS
  methods ( Access = protected )
    
    function [up, udotp, uddotp] = predictImpl(obj, u, udot, uddot)
      %% PREDICTIMPL
      
      
      
      % Split state into components of SO3xIR3 and regular vector space
      so3_u     = u(1:7,:,:);
      so3_udot  = udot(1:6,:,:);
      so3_uddot = uddot(1:6,:,:);
      
      vs_u     = u(8:end,:,:);
      vs_udot  = udot(7:end,:,:);
      vs_uddot = uddot(7:end,:,:);
      
      % Correct each part
      [so3_up, so3_udotp, so3_uddotp] = predictImpl_SO3R3(obj, so3_u, so3_udot, so3_uddot);
      [vs_up , vs_udotp , vs_uddotp ] = predictImpl_VS(obj, vs_u, vs_udot, vs_uddot);
      
      % And put it all back together
      up     = cat(1, so3_up    , vs_up);
      udotp  = cat(1, so3_udotp , vs_udotp);
      uddotp = cat(1, so3_uddotp, vs_uddotp);
      
    end
    
    
    function [uc, udotc, uddotc] = correctImpl(obj, up, udotp, uddotp, inc)
      %% CORRECTIMPL
      
      
      
      % Split state into components of SO3xIR3 and regular vector space
      so3_up     = up(1:7,:,:);
      so3_udotp  = udotp(1:6,:,:);
      so3_uddotp = uddotp(1:6,:,:);
      so3_inc   = inc(1:6);
      
      vs_up     = up(8:end,:,:);
      vs_udotp  = udotp(7:end,:,:);
      vs_uddotp = uddotp(7:end,:,:);
      vs_inc   = inc(7:end);
      
      % Correct each part
      [so3_uc, so3_udotc, so3_uddotc] = correctImpl_SO3R3(obj, so3_up, so3_udotp, so3_uddotp, so3_inc);
      [vs_uc , vs_udotc , vs_uddotc ] = correctImpl_VS(obj, vs_up, vs_udotp, vs_uddotp, vs_inc);
      
      % And put it all back together
      uc     = cat(1, so3_uc    , vs_uc);
      udotc  = cat(1, so3_udotc , vs_udotc);
      uddotc = cat(1, so3_uddotc, vs_uddotc);
      
    end
    
    
    function [up, udotp, uddotp] = predictImpl_SO3R3(obj, u, udot, uddot)
      %% PREDICTIMPL_SO3R3
      
      
      
      % Split data at time step K
      Q_p = tpar2quat(u);
      r_p = tpar2trvec(u);
      % Current rotation matrix
      R_p = quat2rotm(Q_p);
      
      % Split twists into linear and angular components
      O_p = twist2ang(udot);
      % V_p = twist2lin(eta_p);
      Odot_p = twist2ang(uddot);
      % Vdot_p = twist2lin(etadot_p);
      
      % With this formula and DOI:10.1002/nme.1620310103 we can do a simple correction
      % of the convected relative rotation and the associated angular velocities and
      % accelerations.
      T_p = [ 0.0 ; 0.0 ; 0.0 ];
      [T_n, O_n, Odot_n] = predictImpl_VS(obj, T_p, O_p, Odot_p, options);
      
      % Corrected rotation matrix and its associated quaternion
      R_n  = R_p * expSO3(T_n);
      Q_n  = rotm2quat(R_n);
      
      % Convert body-frame velocities, accelerations into world-frame quantities
      [~, v_p, a_p] = SE32SO3xR3(u, udot, uddot);
      
      % Corrected linear positions, velocities, and accelerations in world frame
      [r_n, v_n, a_n] = predictImpl_VS( ...
          obj ...
        , r_p ...
        , twist2lin(v_p) ...
        , twist2lin(a_p) ...
        , options ...
      );
      
      % Project coordinates from SO(3) x IR(3) into SE(3)
      [up, udotp, uddotp] = SO3xR32SE3( ...
          tpar(Q_n, r_n) ...
        , cart2twist(O_n, v_n) ...
        , cart2twist(Odot_n, a_n) ...
      );
      
    end
    
    
    function [uc, udotc, uddotc] = correctImpl_SO3R3(obj, up, udotp, uddotp, inc)
      %% CORRECTIMPL_SO3R3
      
      
      
      % Split data at time step K
      Q_p = tpar2quat(up);
      r_p = tpar2trvec(up);
      % Current rotation matrix
      R_p = quat2rotm(Q_p);
      
      % Split twists into linear and angular components
      O_p = twist2ang(udotp);
      % V_p = twist2lin(eta_p);
      Odot_p = twist2ang(uddotp);
      % Vdot_p = twist2lin(etadot_p);
      
      % Split increment of twists into angular and linear increments
      [inct, incp] = unbundle(inc, 3, 3);
      
      % With this formula and DOI:10.1002/nme.1620310103 we can do a simple correction
      % of the convected relative rotation and the associated angular velocities and
      % accelerations.
      T_p = [ 0.0 ; 0.0 ; 0.0 ];
      [T_n, O_n, Odot_n] = correctImpl_VS(obj, T_p, O_p, Odot_p, inct, options);
      
      % Corrected rotation matrix and its associated quaternion
      R_n  = R_p * expSO3(T_n);
      Q_n  = rotm2quat(R_n);
      
      % Convert body-frame velocities, accelerations into world-frame quantities
      [~, v_p, a_p] = SE32SO3xR3(up, udotp, uddotp);
      
      % Corrected linear positions, velocities, and accelerations in world frame
      [r_n, v_n, a_n] = correctImpl_VS( ...
          obj ...
        , r_p ...
        , twist2lin(v_p) ...
        , twist2lin(a_p) ...
        , incp ...
        , options ...
      );
      
      % Project coordinates from SO(3) x IR(3) into SE(3)
      [uc, udotc, uddotc] = SO3xR32SE3( ...
          tpar(Q_n, r_n) ...
        , cart2twist(O_n, v_n) ...
        , cart2twist(Odot_n, a_n) ...
      );
      
    end
    
  end
  
end
