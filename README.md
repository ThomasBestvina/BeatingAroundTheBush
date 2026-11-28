# BAtB (Beating Around the Bush)

BAtB is a language about beating around the bush.

The program starts as the seed of a bush, you are given the job of growing this bush to compute. But be careful, each vertex has a 0.01% chance of growing on it's own after each command, so don't let the bush become unruly!


| Symbol | Command                                                          |
|--------|------------------------------------------------------------------|
| %      | Trim children                                                    |
| *      | Add one child to vertex                                          |
| >      | Select next child (clamps at next-most child)                    |
| <      | Select previous child (max(0,n))                                 |
| v      | Descend into the selected child, selected child is previous most |
| ^      | Ascend (selected child is previously visited node)               |
| {      | Jump past the matching } if current vertex is leaf               |
| }      | Jump back to matching { if current vertex is not leaf            |
| #      | Grow current vertex by input amount as a character               |
| @      | Print how many descendants a vertex has as a character, wraps    |

Instead of giving an out of bounds error or the like when your clippers are at a non existant node, instead your clippers simply miss. In the case of }, a non existant vertex, is, technically, not a leaf, likewise { requires a node that is a leaf. This means something like v^ does nothing, however, using ^ on the root puts you in an unrecoverable void state where none of the commands do anything, except technically the input command which recieves input but does nothing with it, as a matter of convention, interpreters should halt when this state is reached.

## Hello World
There are two approaches to "Hello, World!" in BAtB, I will give both
The naive approach to 'Hello, World!' has an extremely low chance of success to get all characters correct, but has the highest chance of getting many correct. The other approach has the highest chance of getting all correct, but the lowest chance of getting many correct. I am not sure of a way to make a program that can do it 100% of the time, this is highly dependent on whether the language is turing complete, which I suspect it is not.
The naive approach, in a shortened manner is:
```
*v 72*@
^*>v 101*@
^*>v 108*@@
^*>v 111*@
^*>v 44*@
^*>v 32*@
^*>v 87*@
^*>v 111*@
^*>v 114*@
^*>v 108*@
^*>v 100*@
^*>v 33*@
^*>v 10*@
```
If you'd like to run this, I suggest using python or some such language to expand the integers given.

The non naive approach is:
```
*v*v*v*v*v*v*v*v*v*v*v*v
^^^^^^^^^^^^ Make 12 nodes and go back to root
{*******v} In each node grow 7 until it reaches the bottom node
^^^^^^^^^@ Go up 9 nodes count is exactly 72(H)
^^^*****@ Up 3 to the root Add 5 to reach 101(e)
*******@@ Add 7 to reach 108 print twice(ll)
***@ Add 3 to reach 111.(o)
vvvvvvv****@ Down 7 nodes add 4 to reach 44(,)
v@ Down 1 node count is exactly 32 (' ')
^^^^*******************@ Up 4 nodes add 19 to reach 87(W)
^^^@ Up 3 nodes count is already 111(o)
***@ Add 3 to reach 114(r)
v*****@ Down 1, add 5 to reach 108(l)
v*****@ Down 1, add 5 to reach 100(d)
vvvvv*@ Down 5, add 1 to reach 33(!)
vvv**@ Down 3, add 2 to reach 10 (\n)
```
This will give you hello world successfully about 20% of the time.
There are probably ways to optimize this, an LLM could probably do much better than me, in general, the less commands executed, the higher chance you get what you want.

The short version is:
```
*v*v*v*v*v*v*v*v*v*v*v*v^^^^^^^^^^^^{*******v}^^^^^^^^^@^^^*****@*******@@***@vvvvvvv****@v@^^^^*******************@^^^@***@v*****@v*****@vvvvv*@vvv**@
```


## Truth Machine
I won't put an explanation here, it might be fun to figure out on your own.
This machine will occasionally fail for inputs of 0, for inputs of 1, it will loop infinitely, but will sometimes print 2, and occasionally 3.
```
#@>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>   Input your character, go to child that marks '0'
v*^  Mark 0 by adding a child and come back
> We attempt to go to the right, in the case of 1, this is successful, and the child is a leaf,
in the case of 0 this is not successful and the child is not a leaf we enter the child and check if it is a leaf
v{^^} we enter the child and check if it is a leaf
in the case of 1, it is a leaf, so we skip past to },
in the case of 0, it is not a leaf, so go up once to the root, then once again which exits the program
^{%*************************************************@} go back to root, we enter a loop because its not a leaf, remove all children, add 49 children to make a '1', print, we are not a leaf, so we repeat.
```
The short version is:
```
#@>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>v*^>v{^^}^{%*************************************************@}
```
## Turing Completeness
Without randomness, it is likely turing complete, with, it is uncertain whether this language is turing complete, but it is extremely unlikely that it is, because in the worst case random scenarios, you likely cannot recover a program.


 ## Interping BAtB
 Enter the julia REPL, include src/BeatingAroundTheBush, and use BeatingAroundTheBush.interp("program here")
