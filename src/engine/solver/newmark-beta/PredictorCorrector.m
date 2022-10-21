classdef ( Abstract , Hidden ) PredictorCorrector < handle
  %% PREDICTORCORRECTOR
  
  
  
  %% FINAL METHODS
  methods ( Sealed )
    
    function [up, udotp, uddotp] = predict(obj, u, udot, uddot)
      %% PREDICT
      
      
      
      [up, udotp, uddotp] = predictImpl(obj, u, udot, uddot);
      
    end
    
    
    function [uc, udotc, uddotc] = correct(obj, up, udotp, uddotp, inc)
      %% CORRECT
      
      
      
      [uc, udotc, uddotc] = correctImpl(obj, up, udotp, uddotp, inc);
      
    end
    
  end
  
  
  
  %% ABSTRACT IMPLEMENTATION METHODS
  methods ( Access = protected )
    
    [up, udotp, uddotp] = predictImpl(obj, u, udot, uddot)
    %% PREDICTIMPL
    
    
    [uc, udotc, uddotc] = correctImpl(obj, up, udotp, uddotp, inc)
    %% CORRECTIMPL
    
  end
  
end
