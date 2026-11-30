# Singleton Example

- **Catégorie** : Experts
- **Auteur** : [LukeB](https://www.mql5.com/en/users/lukeb)
- **Publié** : 2019-01-05T19:42Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24015
- **Fichiers** : `The_Singleton.mq5`

> This is a working singleton code example. The sole purpose of this post is to provide a working code sample of a singleton object. A singleton object is created when there 'can be only one' of the object. This is accomplished by making an object's constructor private, and ensuring assignment and copy operations are also private. I was working on an EA and identified that an object should never have more than one copy. I don't expect the EA to ever get large enough for it to actually matter that a singleton is used, but I like the clarity in the code for the object's type. The code follows closely the tutorial at http://www.yolinux.com/TUTORIALS/C++Singleton.html.

## Description

I was working on an EA and identified that an object should never have more than one copy. Most EA's never get large enough for it to actually matter that a singleton is used, but I like the clarity in the code for the object's type.  This is just an update to a years earlier post of this for MQ4; it may be getting to be time to convert everything to MQ5.  
The code follows closely the tutorial at http://www.yolinux.com/TUTORIALS/C++Singleton.html

![](https://c.mql5.com/18/291/image__2.png)

The display of the event count is just to show that the singleton object is working.
