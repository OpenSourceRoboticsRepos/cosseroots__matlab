classdef ( Abstract ) FigureTestCase < matlab.unittest.TestCase
  %% FIGURETESTCASE
  
  
  
  %% INTERNAL PROPERTIES
  properties ( SetAccess = protected )
    
    % Figure object
    Figure
    
  end
  
  
  
  %% SETUP OF METHODS
  methods ( TestMethodSetup )
    
    function makeFigure(obj)
      %% MAKEFIGURE
      
      
      
      obj.Figure = figure('Visible', 'off', 'Name', class(obj));
      
    end
    
  end
  
  
  
  %% TEARDOWN OF METHODS
  methods ( TestMethodTeardown )
    
    function showFigure(obj)
      %% SHOWFIGURE
      
      
      
      obj.Figure.Visible = 'on';
      drawnow();
      
    end
    
  end
  
end
