classdef MakestateDeformationTestCase < matlab.unittest.TestCase
  %% MAKESTATEDEFORMATIONTESTCASE
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    % Deformation
    e     = { rand(6, 1) , rand(6, 13) }
    edot  = { rand(6, 1) , rand(6, 13) }
    eddot = { rand(6, 1) , rand(6, 13) }
    
  end
  
  
  
  %% DEFORMATION STATE TESTS
  methods ( Test , TestTags = {'Deformation'} , ParameterCombination = 'sequential' )
    
    function makestateE(obj, e)
      %% MAKESTATEE
      
      
      
      % Make state
      k = makestate('Deformation', e);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k(1:6,:), IsEqualTo(e));
      
    end
    
    
    function makestateEEdot(obj, e, edot)
      %% MAKESTATEEEDOT
      
      
      
      % Make state
      k = makestate('Deformation', e, edot);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k(1:6,:) , IsEqualTo(e));
      assertThat(obj, k(7:12,:), IsEqualTo(edot));
      
    end
    
    
    function makestateEEdotEddot(obj, e, edot, eddot)
      %% MAKESTATEEEDOTEDDOT
      
      
      
      % Make state
      k = makestate('Deformation', e, edot, eddot);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k( 1:6,:) , IsEqualTo(e));
      assertThat(obj, k( 7:12,:), IsEqualTo(edot));
      assertThat(obj, k(13:18,:), IsEqualTo(eddot));
      
    end
    
    
    function makestateD(obj, e, edot, eddot)
      %% MAKESTATED
      
      
      
      % Make state
      k = makestate('Deformation', [ e ; edot ; eddot ], true);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k( 1:6,:) , IsEqualTo(e));
      assertThat(obj, k( 7:12,:), IsEqualTo(edot));
      assertThat(obj, k(13:18,:), IsEqualTo(eddot));
      
    end
    
  end
  
end
