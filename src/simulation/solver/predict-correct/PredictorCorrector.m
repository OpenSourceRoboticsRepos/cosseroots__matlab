classdef ( Abstract , Hidden ) PredictorCorrector < smms.internal.Algorithm
  %% PREDICTORCORRECTOR
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = {?smms.internal.InternalAccess} )
    
    % Solver object of this predictor-corrector
    Parent
    
  end
  
  
  
  %% FINAL METHODS
  methods ( Sealed )
    
    function [up, udotp, uddotp] = predict(obj, u, udot, uddot)
      %% PREDICT
      
      
      setup(obj);
      
      [up, udotp, uddotp] = predictImpl(obj, u, udot, uddot);
      
    end
    
    
    function [uc, udotc, uddotc] = correct(obj, up, udotp, uddotp, inc)
      %% CORRECT
      
      
      setup(obj);
      
      [uc, udotc, uddotc] = correctImpl(obj, up, udotp, uddotp, inc);
      
    end
    
  end
  
  
  %% INTERNAL ALGORITHM METHODS
  methods ( Access = protected )
    
    function stepImpl(obj)
      %% STEPIMPL
      
      
      throw(MException('NotImplemented', 'Not implemented'));
      
    end
    
  end
  
  
  
  %% ABSTRACT IMPLEMENTATION METHODS
  methods ( Abstract, Access = protected )
    
    [up, udotp, uddotp] = predictImpl(obj, u, udot, uddot)
    %% PREDICTIMPL
    
    
    [uc, udotc, uddotc] = correctImpl(obj, up, udotp, uddotp, inc)
    %% CORRECTIMPL
    
  end
  
end
