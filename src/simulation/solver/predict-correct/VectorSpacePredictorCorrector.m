classdef VectorSpacePredictorCorrector < PredictorCorrector
  %% VECTORSPACEPREDICTORCORRECTOR
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    Beta
    
    Gamma
    
    StepSize
    
  end
  
  
  
  %% FINAL IMPLEMENTATION METHODS
  methods ( Access = protected )
    
    function setupImpl(obj, varargin)
      %% SETUPIMPL
      
      
      obj.Beta     = obj.Parent.Beta;
      obj.Gamma    = obj.Parent.Gamma;
      obj.StepSize = obj.Parent.Simulator.StepSize;
      
    end
    
    function [up, udotp, uddotp] = predictImpl(obj, u, udot, uddot)
      %% PREDICTIMPL
      
      
      
      [up, udotp, uddotp] = predictImpl_VS(obj, u, udot, uddot);
      
    end
    
    
    function [uc, udotc, uddotc] = correctImpl(obj, up, udotp, uddotp, inc)
      %% CORRECTIMPL
      
      
      
      [uc, udotc, uddotc] = correctImpl_VS(obj, up, udotp, uddotp, inc);
      
    end
    
    
    function [up, udotp, uddotp] = predictImpl_VS(obj, u, udot, uddot)
      %% PREDICTIMPL_VS
      
      
      
      b = obj.Beta;
      g = obj.Gamma;
      h = obj.StepSize;
      
      % Assume next accelerations to be zero
      uddotp = 0 .* uddot;
      
      % New velocities
      udotp  =            udot +     h     * ( 1 - g )    * uddot;
      
      % New positions
      up     = u    + h * udot + h * h / 2 * ( 1 - 2 * b) * uddot;
      
    end
    
    
    function [uc, udotc, uddotc] = correctImpl_VS(obj, up, udotp, uddotp, inc)
      %% CORRECTIMPL_VS
      
      
      
      % Extract parametrization of Newmark-Beta scheme from options structure
      b = obj.Beta;
      g = obj.Gamma;
      h = obj.StepSize;
      
      bh = b * h;
      
      % Corrected solutions: positions, velocities, and accelerations
      uc     = up     + inc;
      udotc  = udotp  + inc * g / ( bh );
      uddotc = uddotp + inc     / ( bh * h) ;
      
    end
    
  end
  
end
