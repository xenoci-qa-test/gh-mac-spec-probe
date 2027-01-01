import CoreGraphics
import Geometry

public func offsetX(_ down: CGPoint, _ pieces: [Point], _ i: Int) -> CGPoint {
    let origin = pieces[i].cg
    return CGPoint(x: down.x - origin.x, y: down.y - origin.y)
}
