classdef MakestateJointVariationTestCase < matlab.unittest.TestCase
  %% MAKESTATEJOINTVARIATIONTESTCASE
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    % Joint variation
    vq     = { rand(6, 1) , rand(6, 7) , rand(6, 7, 13) , rand(7, 1) , rand(7, 7) , rand(7, 7, 13) }
    vqdot  = { rand(6, 1) , rand(6, 7) , rand(6, 7, 13) , rand(6, 1) , rand(6, 7) , rand(6, 7, 13) }
    vqddot = { rand(6, 1) , rand(6, 7) , rand(6, 7, 13) , rand(6, 1) , rand(6, 7) , rand(6, 7, 13) }
    
  end
  
  
  
  %% JOINT STATE TESTS
  methods ( Test , TestTags = {'JointVariation'} , ParameterCombination = 'sequential' )
    
    function makestateVq(obj, vq)
      %% MAKESTATEVQ
      
      
      
      % Make state
      k = makestate('JointVariation', vq);
      
      np = size(vq, 1);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k((1:np),:,:), IsEqualTo(vq));
      
    end
    
    
    function makestateVqVqdot(obj, vq, vqdot)
      %% MAKESTATEVQVQDOT
      
      
      
      % Make state
      k = makestate('JointVariation', vq, vqdot);
      
      np = size(vq, 1);
      nr = size(vqdot, 1);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k( 0 + (1:np),:,:), IsEqualTo(vq));
      assertThat(obj, k(np + (1:nr),:,:), IsEqualTo(vqdot));
      
    end
    
    
    function makestateVqVqdotVqddot(obj, vq, vqdot, vqddot)
      %% MAKESTATEVQVQDOTVQDDOT
      
      
      
      % Make state
      k = makestate('JointVariation', vq, vqdot, vqddot);
      
      np = size(vq, 1);
      nr = size(vqdot, 1);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k( 0 +    + (1:np),:,:), IsEqualTo(vq));
      assertThat(obj, k(np +    + (1:nr),:,:), IsEqualTo(vqdot));
      assertThat(obj, k(np + nr + (1:nr),:,:), IsEqualTo(vqddot));
      
    end
    
    
    function makestateVj(obj, vq, vqdot, vqddot)
      %% MAKESTATEVJ
      
      
      
      % Make state
      k = makestate('JointVariation', [ vq ; vqdot ; vqddot ], true);
      
      np = size(vq, 1);
      nr = size(vqdot, 1);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k( 0 +    + (1:np),:,:), IsEqualTo(vq));
      assertThat(obj, k(np +    + (1:nr),:,:), IsEqualTo(vqdot));
      assertThat(obj, k(np + nr + (1:nr),:,:), IsEqualTo(vqddot));
      
    end
    
  end
  
end
