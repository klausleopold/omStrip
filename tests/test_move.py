import unittest
from unittest.mock import patch
import move

class MoveTests(unittest.TestCase):
    def test_invalid_address(self):
        with patch.object(move, "dispatch") as dispatch:
            with self.assertRaises(ValueError):
                move.move("invalid", "", 1, 2)
            dispatch.assert_not_called()

    def test_missing_source(self):
        with patch.object(move, "query", return_value=[]), patch.object(move, "dispatch") as dispatch:
            with self.assertRaises(ValueError):
                move.move("0x1", "", 1, 2)
            dispatch.assert_not_called()

    def test_floating_cross_workspace(self):
        with patch.object(move, "query", return_value=[{"address":"0x1","floating":True}]), patch.object(move, "dispatch") as dispatch, patch.object(move.time,"sleep"):
            move.move("0x1", "", 1, 2)
            dispatch.assert_called_once_with('hl.dsp.window.move({workspace = "2", window = "address:0x1"})')

    def test_floating_same_workspace(self):
        rows=[{"address":"0x1","floating":True},{"address":"0x2","floating":False}]
        with patch.object(move,"query",return_value=rows), patch.object(move,"dispatch") as dispatch:
            move.move("0x1","0x2",1,1)
            dispatch.assert_not_called()

if __name__ == "__main__":
    unittest.main()
