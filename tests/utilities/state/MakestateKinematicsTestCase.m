classdef MakestateKinematicsTestCase < matlab.unittest.TestCase
  %% MAKESTATEKINEMATICSTESTCASE
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    % Kinematics
    g      = { tformrand() , tformrand(13) }
    eta    = { twistrand() , twistrand(13) }
    etadot = { twistrand() , twistrand(13) }
    
  end
  
  
  
  %% KINEMATICS STATE TESTS
  methods ( Test , TestTags = {'Kinematics'} , ParameterCombination = 'sequential' )
    
    function makestateG(obj, g)
      %% MAKESTATEG
      
      
      
      % Make state
      k = makestate('Kinematics', g);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k(1:7,:), IsEqualTo(g));
      
    end
    
    
    function makestateGEta(obj, g, eta)
      %% MAKESTATEGETA
      
      
      
      % Make state
      k = makestate('Kinematics', g, eta);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k(1:7,:) , IsEqualTo(g));
      assertThat(obj, k(8:13,:), IsEqualTo(eta));
      
    end
    
    
    function makestateGEtaDot(obj, g, eta, etadot)
      %% MAKESTATEGETAETADOT
      
      
      
      % Make state
      k = makestate('Kinematics', g, eta, etadot);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k( 1:7,:) , IsEqualTo(g));
      assertThat(obj, k( 8:13,:), IsEqualTo(eta));
      assertThat(obj, k(14:19,:), IsEqualTo(etadot));
      
    end
    
    
    function makestateK(obj, g, eta, etadot)
      %% MAKESTATEK
      
      
      
      % Make state
      k = makestate('Kinematics', [ g ; eta ; etadot ], true);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k( 1:7,:) , IsEqualTo(g));
      assertThat(obj, k( 8:13,:), IsEqualTo(eta));
      assertThat(obj, k(14:19,:), IsEqualTo(etadot));
      
    end
    
  end
  
end
